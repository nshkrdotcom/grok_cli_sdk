Code.require_file("support/example_helper.exs", __DIR__)

alias GrokCliSdk.Examples.Helper
alias GrokCliSdk.Types.{InitEvent, MessageEvent, ResultEvent, ThinkingEvent}

config = Helper.parse!()
Helper.print_header("simple_stream", config)

prompt =
  case config.prompt do
    "Reply with exactly: GROK_SDK_EXAMPLE_OK" ->
      "Write six short numbered sentences about rivers. Do not use tools."

    other ->
      other
  end

options = Helper.options(config)
started_ms = System.monotonic_time(:millisecond)

IO.puts("prompt=#{inspect(prompt)}")
IO.puts("stream:")

{events, delta_text, delta_count, thinking_count, first_delta_ms, last_delta_ms} =
  prompt
  |> GrokCliSdk.execute(options)
  |> Enum.reduce({[], "", 0, 0, nil, nil}, fn event,
                                             {events, delta_text, delta_count, thinking_count,
                                              first_delta_ms, last_delta_ms} ->
    {delta_text, delta_count, thinking_count, first_delta_ms, last_delta_ms} =
      case event do
        %MessageEvent{role: :assistant, delta?: true, content: content}
        when is_binary(content) ->
          elapsed_ms = System.monotonic_time(:millisecond) - started_ms
          IO.puts("+#{elapsed_ms}ms #{inspect(content)}")
          first_delta_ms = first_delta_ms || elapsed_ms

          {delta_text <> content, delta_count + 1, thinking_count, first_delta_ms, elapsed_ms}

        %ThinkingEvent{} ->
          {delta_text, delta_count, thinking_count + 1, first_delta_ms, last_delta_ms}

        _event ->
          {delta_text, delta_count, thinking_count, first_delta_ms, last_delta_ms}
      end

    {[event | events], delta_text, delta_count, thinking_count, first_delta_ms, last_delta_ms}
  end)

events = Enum.reverse(events)
init = Enum.find(events, &match?(%InitEvent{}, &1))
result = Enum.find(events, &match?(%ResultEvent{}, &1))
result_text = Helper.result_text(events)
delta_span_ms = if first_delta_ms && last_delta_ms, do: last_delta_ms - first_delta_ms, else: 0

IO.puts("event_count=#{length(events)}")
IO.puts("delta_count=#{delta_count}")
IO.puts("delta_span_ms=#{delta_span_ms}")
IO.puts("thinking_event_count=#{thinking_count}")
IO.puts("init_model=#{inspect(init && init.model)}")
IO.puts("result_status=#{inspect(result && result.status)}")
IO.puts("delta_text=#{inspect(delta_text)}")
IO.puts("result_text=#{inspect(result_text)}")

if is_nil(init) do
  Mix.raise("expected a live Grok init event")
end

if delta_count < 2 do
  Mix.raise("expected more than one streamed assistant delta, got #{delta_count}")
end

unless is_binary(result_text) and String.trim(result_text) != "" do
  Mix.raise("expected streamed assistant text, got #{inspect(result_text)}")
end
