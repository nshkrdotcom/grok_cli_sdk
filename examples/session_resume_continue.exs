Code.require_file("support/example_helper.exs", __DIR__)

alias GrokCliSdk.Examples.Helper
alias GrokCliSdk.Types.{InitEvent, ResultEvent}

config = Helper.parse!()
Helper.print_header("session_resume_continue", config)

resume_args = Helper.render_args(config, [resume: "grok-session-example"], "Resume render")
continue_args = Helper.render_args(config, [continue: true], "Continue render")

Helper.assert_arg_pair(resume_args, "--resume", "grok-session-example")
Helper.assert_arg(continue_args, "--continue")

case GrokCliSdk.Session.list_sessions(Helper.command_opts(config)) do
  {:ok, sessions} -> IO.puts("listed_sessions=#{length(sessions)}")
  {:error, error} -> Mix.raise("list_sessions failed: #{Exception.message(error)}")
end

cwd = config.cwd || Helper.tmp_dir!("grok-sdk-resume")
options = Helper.options(config, cwd: cwd, max_turns: 1)

first_events =
  "Remember the token GROK_RESUME_TOKEN. Reply with exactly: FIRST_OK"
  |> GrokCliSdk.execute(options)
  |> Enum.to_list()

session_id =
  Enum.find_value(first_events, fn
    %InitEvent{session_id: id} when is_binary(id) and id != "" -> id
    _event -> nil
  end)

unless is_binary(session_id) do
  Mix.raise("expected a live Grok session id from the first run")
end

Helper.assert_result_text(first_events, "FIRST_OK", "first_text")
IO.puts("session_id=#{session_id}")

resume_events =
  session_id
  |> GrokCliSdk.Session.resume_session(
    options,
    "What token did I ask you to remember? Reply with only that token."
  )
  |> Enum.to_list()

resume_text = Helper.result_text(resume_events)
IO.puts("resume_text=#{inspect(resume_text)}")

unless is_binary(resume_text) and String.contains?(resume_text, "GROK_RESUME_TOKEN") do
  Mix.raise("expected resumed session to return GROK_RESUME_TOKEN, got #{inspect(resume_text)}")
end

unless Enum.any?(resume_events, &match?(%ResultEvent{status: :completed}, &1)) do
  Mix.raise("expected a completed resume result")
end
