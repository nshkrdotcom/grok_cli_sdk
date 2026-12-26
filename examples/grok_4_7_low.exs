Code.require_file("support/example_helper.exs", __DIR__)

alias CursorCliSdk.Examples.Helper
alias CursorCliSdk.Types.{InitEvent, ResultEvent, ThinkingEvent}

config =
  Helper.parse!()
  |> Map.put_new(:model, nil)
  |> then(fn config ->
    %{
      config
      | model: config.model || "grok-4.7",
        reasoning_effort: config.reasoning_effort || "low"
    }
  end)

Helper.print_header("grok_4_7_low", config)

prompt =
  case config.prompt do
    "Reply with exactly: CURSOR_SDK_EXAMPLE_OK" ->
      "What is the capital of France? Reply with only the city name."

    other ->
      other
  end

options = Helper.options(config)
{:ok, cli} = CursorCliSdk.CLI.resolve(cli_command: config.cli_command)

{:ok, rendered} =
  CursorCliSdk.Runtime.CLI.render_for_test(
    prompt: prompt,
    options: options
  )

IO.puts("cli_program=#{inspect(cli.program)}")
IO.puts("resolved_model=#{inspect(options.model)}")
IO.puts("resolved_reasoning_effort=#{inspect(options.reasoning_effort)}")
IO.puts("payload_reasoning=#{inspect(options.model_payload && options.model_payload.reasoning)}")
IO.puts("prompt=#{inspect(prompt)}")
IO.puts("argv=#{inspect(rendered.args)}")

Helper.assert_arg_pair(rendered.args, "--model", "grok-4.7")
Helper.assert_arg_pair(rendered.args, "--reasoning-effort", options.reasoning_effort)

unless String.ends_with?(cli.program, "grok") or cli.program == "grok" do
  Mix.raise("expected the real grok CLI, got #{inspect(cli.program)}")
end

events =
  prompt
  |> CursorCliSdk.execute(options)
  |> Enum.to_list()

init = Enum.find(events, &match?(%InitEvent{}, &1))
thinking_count = Enum.count(events, &match?(%ThinkingEvent{}, &1))
result = Enum.find(events, &match?(%ResultEvent{}, &1))
result_text = Helper.result_text(events)

IO.puts("event_count=#{length(events)}")
IO.puts("thinking_event_count=#{thinking_count}")
IO.puts("init_model=#{inspect(init && init.model)}")
IO.puts("result_status=#{inspect(result && result.status)}")
IO.puts("result_text=#{inspect(result_text)}")

if is_nil(init) do
  Mix.raise("expected a live Grok init event")
end

unless is_binary(init.model) and String.contains?(String.downcase(init.model), "grok-4.7") do
  Mix.raise("expected init model grok-4.7, got #{inspect(init.model)}")
end

unless is_binary(result_text) and String.contains?(String.downcase(result_text), "paris") do
  Mix.raise("expected the capital of France in the live result, got #{inspect(result_text)}")
end
