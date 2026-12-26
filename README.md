<p align="center">
  <img src="assets/cursor_cli_sdk.svg" alt="CursorCliSdk" width="200"/>
</p>

<p align="center">
  <a href="https://github.com/nshkrdotcom/cursor_cli_sdk"><img src="https://img.shields.io/badge/GitHub-nshkrdotcom%2Fcursor_cli_sdk-24292e?logo=github" alt="GitHub"/></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"/></a>
</p>

# CursorCliSdk

**0.5.0 runs the Grok CLI.** The default command is `grok`. On 2026-12-25,
`grok models` reported default model `grok-4.7`. The same catalog listed
`grok-4.6` and `grok-4.5`, plus other hosted models such as `composer-2.5`.
Reasoning effort is passed as `--reasoning-effort`. For `grok-4.7` the CLI
accepts `low`, `medium`, `high`, and `xhigh`. Bypass permission emits
`--always-approve`.

The Hex package remains `cursor_cli_sdk`. The OTP app remains
`:cursor_cli_sdk`. The Elixir modules remain `CursorCliSdk.*`. The provider
slot remains `:cursor`.

Elixir SDK for the Grok CLI (`grok`) on that Cursor provider slot. It runs
Grok's headless stream-json mode through `cli_subprocess_core`, projects NDJSON
into typed Elixir events, exposes synchronous and streaming APIs, and provides
governed launch, MCP, model, session, and ASM integration helpers.

## Documentation Menu

- [Getting Started](guides/getting-started.md)
- [Options](guides/options.md)
- [Models](guides/models.md)
- [Configuration](guides/configuration.md)
- [Authentication](guides/authentication.md)
- [Streaming](guides/streaming.md)
- [Synchronous Runs](guides/synchronous.md)
- [Sessions](guides/sessions.md)
- [Error Handling](guides/error-handling.md)
- [Architecture](guides/architecture.md)
- [Governed Launch](guides/governed-launch.md)
- [ASM Integration](guides/asm-integration.md)
- [MCP](guides/mcp.md)
- [Testing](guides/testing.md)
- [Provider Behavior Manifest](guides/provider_behavior_manifest.md)
- [Examples](examples/README.md)
- [Changelog](CHANGELOG.md)
- [License](LICENSE)

## Features

- Lazy streaming with `CursorCliSdk.execute/2`
- One-shot text responses with `CursorCliSdk.run/2`
- Typed event projection for init, assistant message, thinking, tool use, tool result, result, and error events
- Shared Cursor parser and invocation contract from `CliSubprocessCore.ProviderProfiles.Cursor`
- Governed launch validation that rejects caller command, cwd, env, API key, and execution-surface smuggling
- Grok command helpers for version, models, whoami, sessions, and MCP commands
- Session resume and continue helpers
- Runtime configuration for timeouts, stderr buffering, and headless spawn staggering
- ASM SDK lane support through `agent_session_manager`

## Installation

CursorCliSdk 0.5.0 requires Elixir 1.19 or later.

```elixir
def deps do
  [
    {:cursor_cli_sdk, "~> 0.5.0"}
  ]
end
```

The `grok` binary must be available on `PATH`, or pass `cli_command:` in
standalone options. Authenticate with `grok login` or materialize
`XAI_API_KEY` through `CursorCliSdk.Options.api_key`, `Options.env`, or a
governed launch authority.

The package depends on `cli_subprocess_core ~> 0.12.0`. That lower package must
be available before a Hex-only installation can resolve.

## Authentication

Standalone callers provide credentials explicitly:

```elixir
options =
  CursorCliSdk.Options.new!(
    api_key: System.fetch_env!("XAI_API_KEY"),
    permission_mode: :bypass
  )
```

The library never reads `System.get_env/1` from `lib/**`. Application code owns
environment lookup. In governed mode, credentials come from
`CliSubprocessCore.GovernedAuthority`; caller-supplied `api_key`, `cwd`, `env`,
`cli_command`, and `execution_surface` are rejected.

See [Authentication](guides/authentication.md) and
[Governed Launch](guides/governed-launch.md).

## Quick Start

Streaming:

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

Run the live version with `mix run examples/simple_stream.exs`.

Synchronous:

```elixir
{:ok, text} =
  CursorCliSdk.run(
    "Reply with exactly: OK",
    CursorCliSdk.Options.new!(permission_mode: :bypass)
  )
```

Workspace placement:

```elixir
options =
  CursorCliSdk.Options.new!(
    cwd: "/workspace/app",
    model: "grok-4.7",
    permission_mode: :plan
  )
```

`cwd` is the only workspace field. It becomes the process cwd and Grok's
`--cwd <cwd>` argv pair.

Sessions:

```elixir
{:ok, sessions} = CursorCliSdk.Session.list_sessions()

events =
  CursorCliSdk.Session.resume_session(
    hd(sessions).id,
    CursorCliSdk.Options.new!(permission_mode: :bypass),
    "Continue with a one-sentence summary."
  )

Enum.to_list(events)
```

## Examples

Run the SDK-owned example suite with:

```bash
bash examples/run_all.sh
```

See [Examples](examples/README.md) for the full inventory. These are direct SDK
examples; ASM provider examples live in `agent_session_manager/examples`.

## Event Types

| Struct | Meaning |
| --- | --- |
| `CursorCliSdk.Types.InitEvent` | Cursor `system/init` metadata such as session, model, and cwd |
| `CursorCliSdk.Types.MessageEvent` | User or assistant message content; assistant deltas set `delta?: true` |
| `CursorCliSdk.Types.ThinkingEvent` | Cursor thinking/progress text when emitted |
| `CursorCliSdk.Types.ToolUseEvent` | Tool call name, call id, and input |
| `CursorCliSdk.Types.ToolResultEvent` | Tool call result payload |
| `CursorCliSdk.Types.ResultEvent` | Final status, stop reason, result text, usage, and timing |
| `CursorCliSdk.Types.ErrorEvent` | Stream or CLI error projected into a typed event |

## Headless Invocation Contract

The canonical streaming command shape is:

```bash
grok -p --output-format stream-json --include-partial-messages [options] "prompt text"
```

The prompt is positional. There is no `--prompt` flag in this SDK contract.

## ASM Integration

`agent_session_manager` can run Cursor through either lane:

- `:core` lane: `CliSubprocessCore.ProviderProfiles.Cursor`
- `:sdk` lane: `CursorCliSdk.Runtime.CLI` when `cursor_cli_sdk` is present

See [ASM Integration](guides/asm-integration.md).

## Troubleshooting

| Symptom | Check |
| --- | --- |
| `grok` not found | Install the Grok CLI or pass `cli_command:` |
| Auth failure / exit 41 | Confirm `grok login` or materialized `XAI_API_KEY` |
| Immediate exit in many concurrent runs | Lower app concurrency or increase `spawn_stagger_ms` |
| Stream timeout | Increase `timeout_ms` on `CursorCliSdk.Options` |
| No assistant text from `run/2` | Inspect streaming events with `execute/2` and stderr diagnostics |

## Links

- [Grok CLI](https://x.ai)
- [cli_subprocess_core](https://github.com/nshkrdotcom/cli_subprocess_core)
- [agent_session_manager](https://github.com/nshkrdotcom/agent_session_manager)
