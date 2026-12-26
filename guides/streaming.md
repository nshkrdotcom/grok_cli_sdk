# Streaming

`GrokCliSdk.execute/2` returns a lazy stream of typed events.

```elixir
options =
  GrokCliSdk.Options.new!(
    model: "grok-4.7",
    reasoning_effort: "low"
  )

GrokCliSdk.execute(
  "Write 12 numbered facts about rivers, about 15 words each. One per line. Do not use tools.",
  options
)
|> Enum.each(fn
  %GrokCliSdk.Types.MessageEvent{role: :assistant, delta?: true, content: text} ->
    IO.write(text)

  _event ->
    :ok
end)
```

Run `mix run examples/simple_stream.exs` or
`bash examples/run_all.sh simple_stream`. The example writes text as it arrives,
then reports `delta_count`, `first_delta_ms`, `last_delta_ms` and `delta_span_ms`.
It checks that the joined deltas match the completed result without replaying
the answer. These times measure delivery to the SDK. A short reply such as `1 2 3` can arrive
in a single burst, and the terminal controls how often it redraws.

## Event Projection

The SDK delegates Grok NDJSON parsing to
`CliSubprocessCore.ProviderProfiles.Grok` and then projects core events into
SDK structs:

- `GrokCliSdk.Types.InitEvent`
- `GrokCliSdk.Types.MessageEvent`
- `GrokCliSdk.Types.ThinkingEvent`
- `GrokCliSdk.Types.ToolUseEvent`
- `GrokCliSdk.Types.ToolResultEvent`
- `GrokCliSdk.Types.ResultEvent`
- `GrokCliSdk.Types.ErrorEvent`

## Assistant Deltas and Final Snapshots

Grok can emit partial assistant text and final assistant snapshots. The core
profile tags final snapshots so the SDK can expose deltas without duplicating
the final text. Use `MessageEvent.delta?` to distinguish streamed text from a
final assistant snapshot.

## Backpressure

The stream only receives the next event when the enumerable is consumed. The
subprocess still runs underneath, so callers should consume promptly or collect
into a supervised process when doing expensive work per event.

## Stderr

Stderr is diagnostics only. It is not parsed as JSON. Fatal stream errors carry
the stderr tail when available, bounded by `max_stderr_buffer_bytes`.

## Timeouts

`Options.timeout_ms` controls how long the stream waits for the next event.
Increase it for long-running prompts:

```elixir
GrokCliSdk.Options.new!(timeout_ms: 600_000)
```

## Stopping a dedicated run

`GrokCliSdk.execute_attempt(prompt, options, control)` returns `{:ok, events, handle}`. Consume the stream once. After an early halt call `CliSubprocessCore.Attempt.close(handle, :consumer_closed, 6_000)`.

A cancellation acknowledgment records the decision. Check the receipt for
`:transport_closed` before reusing resources. A wait timeout leaves cleanup
running. Local transport closure cannot prove descendant exit, remote
termination or the end of billing.
