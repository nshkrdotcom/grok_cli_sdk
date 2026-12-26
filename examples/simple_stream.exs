Code.require_file("support/example_helper.exs", __DIR__)

alias CursorCliSdk.Examples.Helper
alias CursorCliSdk.Types.{InitEvent, MessageEvent, ResultEvent, ThinkingEvent}

config = Helper.parse!()
Helper.print_header("simple_stream", config)

prompt =
  case config.prompt do
    "Reply with exactly: GROK_SDK_EXAMPLE_OK" ->
      "Count from 1 to 3. Reply with only those three numbers, one per line."

    other ->
      other
  end

options = Helper.options(config)

IO.puts("prompt=#{inspect(prompt)}")
IO.puts("stream:")

{events, delta_text, delta_count, thinking_count} =
  prompt
  |> CursorCliSdk.execute(options)
  |> Enum.reduce({[], "", 0, 0}, fn event, {events, delta_text, delta_count, thinking_count} ->
    {delta_text, delta_count, thinking_count} =
      case event do
        %MessageEvent{role: :assistant, delta?: true, content: content}
        when is_binary(content) ->
          IO.write(content)
          {delta_text <> content, delta_count + 1, thinking_count}

        %ThinkingEvent{} ->
          {delta_text, delta_count, thinking_count + 1}

        _event ->
          {delta_text, delta_count, thinking_count}
      end

    {[event | events], delta_text, delta_count, thinking_count}
  end)

events = Enum.reverse(events)
IO.puts("")

init = Enum.find(events, &match?(%InitEvent{}, &1))
result = Enum.find(events, &match?(%ResultEvent{}, &1))
result_text = Helper.result_text(events)

IO.puts("event_count=#{length(events)}")
IO.puts("delta_count=#{delta_count}")
IO.puts("thinking_event_count=#{thinking_count}")
IO.puts("init_model=#{inspect(init && init.model)}")
IO.puts("result_status=#{inspect(result && result.status)}")
IO.puts("delta_text=#{inspect(delta_text)}")
IO.puts("result_text=#{inspect(result_text)}")

if is_nil(init) do
  Mix.raise("expected a live Grok init event")
end

if delta_count < 1 do
  Mix.raise("expected streamed assistant deltas, got #{delta_count}")
end

unless is_binary(result_text) and String.contains?(result_text, "1") and
         String.contains?(result_text, "2") and String.contains?(result_text, "3") do
  Mix.raise("expected the streamed count 1 2 3, got #{inspect(result_text)}")
end
