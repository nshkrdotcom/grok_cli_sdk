# Getting Started

`GrokCliSdk` runs the Grok CLI (`grok`) from Elixir. The SDK expects
the CLI to be installed and authenticated before live commands run.

## Prerequisites

- Elixir 1.19 or later
- Grok CLI available as `grok` on `PATH`, or an explicit `cli_command`
- Grok authentication through `grok login` or a caller-provided `XAI_API_KEY`.
  The CLI also accepts legacy `GROK_CODE_XAI_API_KEY` when `XAI_API_KEY` is
  unset. See [Authentication](authentication.md) for details.
- Optional model and effort selection. The 2026-12-25 default model is
  `grok-4.7`. Pass `model:` and `reasoning_effort:` when a run must pin those
  values.

## Install

```elixir
def deps do
  [
    {:grok_cli_sdk, "~> 0.6.0"}
  ]
end
```

Run `mix deps.get`, then check your CLI login with `grok whoami`. For an
interactive sign-in, use `grok login`.

## Stream Events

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

`execute/2` returns a lazy enumerable. The subprocess is started when the stream
is enumerated and is closed when the stream finishes.

## One-Shot Text

```elixir
{:ok, text} =
  GrokCliSdk.run(
    "Reply with exactly: OK",
    GrokCliSdk.Options.new!(model: "grok-4.7", reasoning_effort: :low)
  )
```

Use `run/2` when only final assistant text matters. Use `execute/2` when tool
events, init metadata, thinking text, usage, stderr diagnostics, or partial
assistant deltas matter.

## Workspace

```elixir
options =
  GrokCliSdk.Options.new!(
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
mix run examples/grok_4_7_low.exs
mix run examples/headless_tools.exs
mix run examples/session_resume_continue.exs
mix run examples/promotion_path/sdk_direct_grok.exs
bash examples/run_all.sh
```

Live examples default to `grok-4.7` and `--reasoning-effort low`.
`examples/structured_output.exs` still emits `--json-schema`. When Grok Build 2.0.25
rejects the flag on Cursor-managed inference, the example exits with
code 20 and `run_all.sh` marks it as skipped.

The HexDocs Examples page is sourced from
[examples/README.md](../examples/README.md).
