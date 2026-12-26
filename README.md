<p align="center">
  <img src="assets/grok_cli_sdk.svg" alt="GrokCliSdk" width="200"/>
</p>

<p align="center">
  <a href="https://github.com/nshkrdotcom/grok_cli_sdk"><img src="https://img.shields.io/badge/GitHub-nshkrdotcom%2Fgrok_cli_sdk-24292e?logo=github" alt="GitHub"/></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"/></a>
</p>

# GrokCliSdk

**0.5.0 runs the Grok CLI.** The default command is `grok`. On 2026-12-25,
`grok models` reported default model `grok-4.7`. The same catalog listed
`grok-4.6` and `grok-4.5`, plus other hosted models such as `composer-2.5`.
Reasoning effort is passed as `--reasoning-effort`. For `grok-4.7` the CLI
accepts `low`, `medium`, `high`, and `xhigh`. Bypass permission emits
`--always-approve`.

The Hex package is `grok_cli_sdk`. The OTP app is `:grok_cli_sdk`. The
Elixir modules are `GrokCliSdk.*`. The provider slot is `:grok`. This
0.5.0 release is the first package under those names. The previous Hex
package was [`cursor_cli_sdk`](https://hex.pm/packages/cursor_cli_sdk);
its last published version is 0.4.1, and that package will be retired
later.

Elixir SDK for the Grok CLI (`grok`) on the `:grok` provider slot. It runs
Grok's headless stream-json mode through `cli_subprocess_core`, projects NDJSON
into typed Elixir events, exposes synchronous and streaming APIs, and provides
governed launch, MCP, model, session, and ASM integration helpers.

## GROK ROADMAP

As of 2026-12-25 this roadmap is based on
[xai-org/grok-build](https://github.com/xai-org/grok-build)
`SOURCE_REV` `559751fdcec02d413e4c57c8832ab275e4f44980` (clone HEAD
`2bdd1d6a6369de0e8c68132ea4539e9abd9e14a8`, 2026-09-29) and installed CLI
`grok 2.0.25 (d45bc0d81417, public 1.0.116)`.

**In this 0.5.0 checkout**

- Headless `stream-json`, `grok-4.7`, `--reasoning-effort`, streaming deltas
- `--json-schema` structured output, lifted onto `ResultEvent.object`
- Headless `--tools`, `--disallowed-tools`, `--allow`, `--deny`, `--max-turns`
- Session resume/continue in the SDK, and ASM exact continuation for `:grok`

Native `--json-schema` is blocked on Grok Build 2.0 unified login. This
host's current login uses Cursor-managed inference, and the CLI refuses
the flag. The SDK still emits `--json-schema` and still lifts a
schema-conforming reply onto `ResultEvent.object` when the CLI accepts
the flag. Ordinary runs, streaming, tools, and resume work on the current
login. `examples/structured_output.exs` reports the block and exits 20 so
`run_all.sh` skips it.

**Deferred: ACP**

ACP (`grok agent stdio`) is a long-lived JSON-RPC session, not another
headless flag. Do not pile it into `grok_cli_sdk` alone. Generic ACP framing,
session lifecycle, and permission round-trips belong in `cli_subprocess_core`
or in a shared layer between core and the provider SDKs, so
`agent_session_manager` can stay a session runtime. Whether that shared layer
should be a new package is still open. Anything reusable by more than one SDK
should be built once, in the generic owner.

**Later CLI / SDK work**

- `--prompt-file` and `--prompt-json`
- Optional `streaming-json` decoder beside the current `stream-json` parser
- MCP `add` / `remove` / `doctor`; sessions `search` / `delete`
- `--disable-web-search`, `--no-subagents`, `--agent`, `--agents`

**Out of scope**

- xAI Python/TypeScript model-API SDKs, cloud agents, and the Grok TUI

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
- [GROK ROADMAP](#grok-roadmap)
- [Changelog](CHANGELOG.md)
- [License](LICENSE)

## Features

- Lazy streaming with `GrokCliSdk.execute/2`
- One-shot text responses with `GrokCliSdk.run/2`
- Typed event projection for init, assistant message, thinking, tool use, tool result, result, and error events
- Shared Grok parser and invocation contract from `CliSubprocessCore.ProviderProfiles.Grok`
- Governed launch validation that rejects caller command, cwd, env, API key, and execution-surface smuggling
- Grok command helpers for version, models, whoami, sessions, and MCP commands
- Session resume and continue helpers
- Runtime configuration for timeouts, stderr buffering, and headless spawn staggering
- ASM SDK lane support through `agent_session_manager`

## Installation

GrokCliSdk 0.5.0 requires Elixir 1.19 or later.

```elixir
def deps do
  [
    {:grok_cli_sdk, "~> 0.5.0"}
  ]
end
```

The `grok` binary must be available on `PATH`, or pass `cli_command:` in
standalone options. Authenticate with `grok login` or materialize
`XAI_API_KEY` through `GrokCliSdk.Options.api_key`, `Options.env`, or a
governed launch authority. The installed CLI also accepts legacy
`GROK_CODE_XAI_API_KEY` when `XAI_API_KEY` is unset. Current public docs
brand the platform SpaceXSI; the API credential name stayed `XAI_API_KEY`.

The package depends on `cli_subprocess_core ~> 0.12.0`. That lower package must
be available before a Hex-only installation can resolve.

## Authentication

Standalone callers provide credentials explicitly:

```elixir
options =
  GrokCliSdk.Options.new!(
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

Run the live version with `mix run examples/simple_stream.exs`.

Synchronous:

```elixir
{:ok, text} =
  GrokCliSdk.run(
    "Reply with exactly: OK",
    GrokCliSdk.Options.new!(permission_mode: :bypass)
  )
```

Workspace placement:

```elixir
options =
  GrokCliSdk.Options.new!(
    cwd: "/workspace/app",
    model: "grok-4.7",
    permission_mode: :plan
  )
```

`cwd` is the only workspace field. It becomes the process cwd and Grok's
`--cwd <cwd>` argv pair.

Sessions:

```elixir
{:ok, sessions} = GrokCliSdk.Session.list_sessions()

events =
  GrokCliSdk.Session.resume_session(
    hd(sessions).id,
    GrokCliSdk.Options.new!(permission_mode: :bypass),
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
| `GrokCliSdk.Types.InitEvent` | Grok `system/init` metadata such as session, model, and cwd |
| `GrokCliSdk.Types.MessageEvent` | User or assistant message content; assistant deltas set `delta?: true` |
| `GrokCliSdk.Types.ThinkingEvent` | Grok thinking/progress text when emitted |
| `GrokCliSdk.Types.ToolUseEvent` | Tool call name, call id, and input |
| `GrokCliSdk.Types.ToolResultEvent` | Tool call result payload |
| `GrokCliSdk.Types.ResultEvent` | Final status, stop reason, result text, usage, and timing |
| `GrokCliSdk.Types.ErrorEvent` | Stream or CLI error projected into a typed event |

## Headless Invocation Contract

The canonical streaming command shape is:

```bash
grok -p --output-format stream-json --include-partial-messages [options] "prompt text"
```

The prompt is positional. There is no `--prompt` flag in this SDK contract.

## ASM Integration

`agent_session_manager` can run Grok through either lane:

- `:core` lane: `CliSubprocessCore.ProviderProfiles.Grok`
- `:sdk` lane: `GrokCliSdk.Runtime.CLI` when `grok_cli_sdk` is present

See [ASM Integration](guides/asm-integration.md).

## Troubleshooting

| Symptom | Check |
| --- | --- |
| `grok` not found | Install the Grok CLI or pass `cli_command:` |
| Auth failure / exit 41 | Confirm `grok login` or materialized `XAI_API_KEY` |
| `--json-schema` refused | Native structured output is blocked on this Grok Build 2.0 unified login |
| Immediate exit in many concurrent runs | Lower app concurrency or increase `spawn_stagger_ms` |
| Stream timeout | Increase `timeout_ms` on `GrokCliSdk.Options` |
| No assistant text from `run/2` | Inspect streaming events with `execute/2` and stderr diagnostics |

## Links

- [Grok CLI](https://x.ai)
- [cli_subprocess_core](https://github.com/nshkrdotcom/cli_subprocess_core)
- [agent_session_manager](https://github.com/nshkrdotcom/agent_session_manager)
