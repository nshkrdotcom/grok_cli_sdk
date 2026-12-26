# Streaming

`GrokCliSdk.execute/2` returns a lazy stream of typed events.

```elixir
options =
  GrokCliSdk.Options.new!(
    model: "grok-4.7",
    reasoning_effort: "low",
    permission_mode: :bypass
  )

GrokCliSdk.execute(
  "Count from 1 to 3. Reply with only those three numbers, one per line.",
  options
)
|> Enum.each(fn
  %GrokCliSdk.Types.MessageEvent{role: :assistant, delta?: true, content: text} ->
    IO.write(text)

  _event ->
    :ok
end)
```

The checked live example is `mix run examples/simple_stream.exs`.

A short reply such as `1 2 3` can arrive as several assistant deltas in one
burst after thinking. That still counts as streaming. Prove it by counting
`MessageEvent` values with `delta?: true` before the final snapshot, not by
waiting for the three lines to appear a second apart.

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
