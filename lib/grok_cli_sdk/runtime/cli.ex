defmodule GrokCliSdk.Runtime.CLI do
  @moduledoc """
  Session-oriented runtime for Grok Agent CLI streams.
  """

  alias CliSubprocessCore.Event, as: CoreEvent
  alias CliSubprocessCore.Payload
  alias CliSubprocessCore.ProviderProfiles.Grok, as: CoreGrok
  alias CliSubprocessCore.Session
  alias GrokCliSdk.{CLI, Options, Types}

  @runtime_metadata %{lane: :grok_sdk}
  @default_session_event_tag :grok_cli_sdk_runtime_cli
  @capabilities [
    :interrupt,
    :mcp,
    :plan,
    :plugins,
    :resume,
    :sandbox,
    :streaming,
    :structured_output,
    :tools,
    :worktrees
  ]

  defmodule ProjectionState do
    @moduledoc false
    defstruct result_received?: false

    @type t :: %__MODULE__{result_received?: boolean()}
  end

  defmodule Profile do
    @moduledoc false

    @behaviour CliSubprocessCore.ProviderProfile

    alias CliSubprocessCore.ProviderProfiles.Grok, as: CoreGrok
    alias GrokCliSdk.CLI

    @impl true
    def id, do: :grok

    @impl true
    def capabilities, do: CoreGrok.capabilities()

    @impl true
    def build_invocation(opts) when is_list(opts), do: CLI.build_invocation(opts)

    @impl true
    def init_parser_state(opts), do: CoreGrok.init_parser_state(opts)

    @impl true
    def decode_stdout(line, state), do: CoreGrok.decode_stdout(line, state)

    @impl true
    def decode_stderr(chunk, state), do: CoreGrok.decode_stderr(chunk, state)

    @impl true
    def handle_exit(reason, state), do: CoreGrok.handle_exit(reason, state)

    @impl true
    def transport_options(opts) when is_list(opts), do: CoreGrok.transport_options(opts)
  end

  @type start_option ::
          {:attempt, struct() | nil}
          | {:prompt, String.t()}
          | {:options, Options.t()}
          | {:subscriber, {pid(), reference()}}
          | {:metadata, map()}
          | {:session_event_tag, atom()}

  @doc "Start a dedicated CLI session with a separately awaitable cleanup handle."
  def start_attempt(opts, control \\ []),
    do: CliSubprocessCore.Attempt.start(__MODULE__, opts, control)

  @spec start_session([start_option()]) ::
          {:ok, pid(), %{info: map(), projection_state: map(), temp_dir: nil}}
          | {:error, term()}
  def start_session(opts) when is_list(opts) do
    prompt = Keyword.fetch!(opts, :prompt)
    options = opts |> Keyword.get(:options, %Options{}) |> Options.validate!()

    session_opts =
      prompt
      |> CLI.build_session_options(options, opts)
      |> Keyword.merge(Options.execution_surface_options(options))
      |> Keyword.update(:metadata, @runtime_metadata, &Map.merge(@runtime_metadata, &1))

    session_opts = Keyword.merge(session_opts, Keyword.take(opts, [:attempt]))

    case Session.start_session(session_opts) do
      {:ok, session, info} ->
        {:ok, session,
         %{
           info: put_session_event_tag(info, session_opts),
           projection_state: new_projection_state(info),
           temp_dir: nil
         }}

      {:error, _reason} = error ->
        error
    end
  rescue
    error in [ArgumentError, KeyError] -> {:error, error}
  catch
    :exit, reason -> {:error, reason}
  end

  @spec subscribe(pid(), pid(), reference()) :: :ok | {:error, term()}
  def subscribe(session, pid, ref) when is_pid(session) and is_pid(pid) and is_reference(ref),
    do: Session.subscribe(session, pid, ref)

  @spec send_input(pid(), iodata(), keyword()) :: :ok | {:error, term()}
  def send_input(session, input, _opts \\ []) when is_pid(session),
    do: Session.send_input(session, input)

  @spec end_input(pid()) :: :ok | {:error, term()}
  def end_input(session) when is_pid(session), do: Session.end_input(session)

  @spec interrupt(pid()) :: :ok | {:error, term()}
  def interrupt(session) when is_pid(session), do: Session.interrupt(session)

  @spec close(pid()) :: :ok
  def close(session) when is_pid(session), do: Session.close(session)

  @spec info(pid()) :: map()
  def info(session) when is_pid(session), do: Session.info(session)

  @spec session_event_tag() :: atom()
  def session_event_tag, do: @default_session_event_tag

  @spec capabilities() :: [atom()]
  def capabilities, do: @capabilities

  @spec new_projection_state(map()) :: map()
  def new_projection_state(_info \\ %{}), do: %ProjectionState{}

  @spec project_event(CoreEvent.t(), map()) :: {[Types.stream_event()], map()}
  def project_event(
        %CoreEvent{kind: :result} = event,
        %ProjectionState{result_received?: false} = state
      ) do
    {Types.project_core_event(event), %{state | result_received?: true}}
  end

  def project_event(%CoreEvent{kind: :result}, %ProjectionState{} = state), do: {[], state}

  def project_event(%CoreEvent{} = event, %ProjectionState{} = state) do
    {Types.project_core_event(event), state}
  end

  @spec stderr_chunk(CoreEvent.t()) :: String.t() | nil
  def stderr_chunk(%CoreEvent{kind: :stderr, payload: %Payload.Stderr{content: content}}),
    do: content

  def stderr_chunk(_event), do: nil

  @doc false
  @spec render_for_test(keyword()) :: {:ok, map()} | {:error, term()}
  def render_for_test(opts) when is_list(opts) do
    prompt = Keyword.get(opts, :prompt, "Hello")
    options = opts |> Keyword.get(:options, %Options{}) |> Options.validate!()

    with {:ok, invocation} <- CLI.build_invocation(prompt: prompt, options: options) do
      {:ok,
       %{
         provider: :grok,
         args: invocation.args,
         cwd: invocation.cwd,
         env: invocation.env,
         clear_env?: invocation.clear_env?,
         provider_native: %{
           mode: options.mode,
           permission_mode: options.permission_mode,
           sandbox: options.sandbox,
           approve_mcps: options.approve_mcps,
           worktree: options.worktree,
           plugin_dirs: options.plugin_dirs
         }
       }}
    end
  rescue
    error in [ArgumentError, KeyError] -> {:error, error}
  end

  defp put_session_event_tag(info, opts) when is_map(info) do
    Map.put(info, :session_event_tag, Keyword.fetch!(opts, :session_event_tag))
  end
end
