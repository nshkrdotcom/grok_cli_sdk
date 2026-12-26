# Getting Started

`CursorCliSdk` runs the Grok CLI (`grok`) from Elixir. The SDK expects
the CLI to be installed and authenticated before live commands run.

## Prerequisites

- Elixir 1.19 or later
- Grok CLI available as `grok` on `PATH`, or an explicit `cli_command`
- Grok authentication through `grok login` or a caller-provided `XAI_API_KEY`
- Optional model and effort selection. The 2026-12-25 default model is
  `grok-4.7`. Pass `model:` and `reasoning_effort:` when a run must pin those
  values.

## Install

```elixir
def deps do
  [
    {:cursor_cli_sdk, "~> 0.5.0"}
  ]
end
```

## Stream Events

```elixir
options =
  CursorCliSdk.Options.new!(
    model: "grok-4.7",
    reasoning_effort: "low",
    permission_mode: :bypass
  )

CursorCliSdk.execute(
  "Count from 1 to 3. Reply with only those three numbers, one per line.",
  options
)
|> Enum.each(fn
  %CursorCliSdk.Types.MessageEvent{role: :assistant, delta?: true, content: text} ->
    IO.write(text)

  _event ->
    :ok
end)
```

`execute/2` returns a lazy enumerable. The subprocess is started when the stream
is enumerated and is closed when the stream finishes.

## One-Shot Text

```elixir
{:ok, text} =
  CursorCliSdk.run(
    "Reply with exactly: OK",
    CursorCliSdk.Options.new!(permission_mode: :bypass)
  )
```

Use `run/2` when only final assistant text matters. Use `execute/2` when tool
events, init metadata, thinking text, usage, stderr diagnostics, or partial
assistant deltas matter.

## Workspace

```elixir
options =
  CursorCliSdk.Options.new!(
    cwd: "/workspace/app",
    permission_mode: :plan
  )
```

`cwd` is the only workspace option. It is used as the process cwd and mapped to
Grok's `--cwd <cwd>` flag. There is no `:workspace` option.

## Real Examples

Run the checked examples under the repository root:

```bash
mix run examples/simple_stream.exs
mix run examples/promotion_path/sdk_direct_cursor.exs
```

With provider credentials configured, run:

```bash
mix run examples/simple_stream.exs
bash examples/run_all.sh
```

The HexDocs Examples page is sourced from
[examples/README.md](../examples/README.md).
