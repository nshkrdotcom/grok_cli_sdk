Code.require_file("support/example_helper.exs", __DIR__)

alias GrokCliSdk.Examples.Helper
alias GrokCliSdk.Types.{InitEvent, MessageEvent, ResultEvent, ThinkingEvent}

config = Helper.parse!()
Helper.print_header("simple_stream", config)

prompt =
  case config.prompt do
    "Reply with exactly: GROK_SDK_EXAMPLE_OK" ->
      "Write 12 numbered facts about rivers, about 15 words each. One per line. Do not use tools."

    other ->
      other
  end

options = Helper.options(config)
started_ms = System.monotonic_time(:millisecond)

IO.puts("prompt=#{inspect(prompt)}")
IO.puts("stream:")

events =
  prompt
  |> GrokCliSdk.execute(options)
  |> Enum.map(fn event ->
    elapsed = System.monotonic_time(:millisecond) - started_ms

    case event do
      %MessageEvent{role: :assistant, delta?: true, content: text} ->
        IO.write(text)

      _ ->
        :ok
    end

    {elapsed, event}
  end)

IO.puts("")

deltas =
  for {ms, %MessageEvent{role: :assistant, delta?: true, content: text}} <- events,
      text != "",
      do: {ms, text}

if length(deltas) < 2 do
  Mix.raise("expected more than one streamed assistant delta, got #{length(deltas)}")
end

{first_ms, _} = hd(deltas)
{last_ms, _} = List.last(deltas)
init = Enum.find_value(events, fn {_, e} -> match?(%InitEvent{}, e) && e end)
result = Enum.find_value(events, fn {_, e} -> match?(%ResultEvent{}, e) && e end)

unless init && match?(%ResultEvent{status: :completed}, result) do
  Mix.raise("expected a live Grok init and completed result")
end

if Enum.map_join(deltas, &elem(&1, 1)) != result.result do
  Mix.raise("streamed assistant deltas did not match the final result")
end

IO.puts("event_count=#{length(events)}")
IO.puts("delta_count=#{length(deltas)}")
IO.puts("first_delta_ms=#{first_ms}")
IO.puts("last_delta_ms=#{last_ms}")
IO.puts("delta_span_ms=#{last_ms - first_ms}")
IO.puts("thinking_event_count=#{Enum.count(events, &match?({_, %ThinkingEvent{}}, &1))}")
IO.puts("init_model=#{inspect(init.model)}")
IO.puts("result_status=#{inspect(result.status)}")
IO.puts("stream_matches_result=true")
