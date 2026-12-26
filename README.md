<p align="center">
  <img src="assets/grok_cli_sdk.svg" alt="GrokCliSdk" width="200" height="200">
</p>

<p align="center">
  <a href="https://github.com/nshkrdotcom/grok_cli_sdk"><img src="https://img.shields.io/badge/GitHub-nshkrdotcom%2Fgrok__cli__sdk-24292e?logo=github" alt="GitHub"></a>
  <a href="https://github.com/nshkrdotcom/grok_cli_sdk/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
</p>

# GrokCliSdk

GrokCliSdk runs the [Grok CLI](https://github.com/xai-org/grok-build) from Elixir.
Use `GrokCliSdk.run/2` for a single text response or `GrokCliSdk.execute/2`
to stream typed events as Grok generates text, calls tools, and reports usage.

**Version 0.5.0 is the first Hex release of `grok_cli_sdk`.** It continues
the work of [`cursor_cli_sdk`](https://hex.pm/packages/cursor_cli_sdk).
Version 0.4.1 was the last Cursor runtime release. The final 0.4.2 patch
announces its retirement and leaves that runtime unchanged.

If you’re migrating, update your dependency and OTP application to
`:grok_cli_sdk`, use the `GrokCliSdk` namespace, and select `:grok` in
Agent Session Manager (ASM). The SDK now runs `grok` in place of `agent`.

[Quick start](#quick-start) · [Guides](#guides) · [Examples](examples/README.md) ·
[Roadmap](#grok-roadmap) · [Changelog](CHANGELOG.md) · [License](LICENSE)

## Installation

Use Elixir 1.19 or later. Add the SDK to your dependencies in `mix.exs`.

```elixir
def deps do
  [
    {:grok_cli_sdk, "~> 0.6.0"}
  ]
end
```

Run `mix deps.get`. Mix also installs
[`cli_subprocess_core ~> 0.13.0`](https://hex.pm/packages/cli_subprocess_core),
which manages the subprocess and parses the CLI’s newline-delimited JSON.

Install Grok on the machine that will run your application. Put `grok` on
`PATH` or pass its path as `:cli_command` for standalone runs. For an
interactive login, run the following as the same OS user as the application.

```bash
grok login
grok whoami
grok models
```

For API keys and managed environments, see [Authentication](#authentication).

## Quick start

### Get a single response

```elixir
options = GrokCliSdk.Options.new!(model: "grok-4.7", reasoning_effort: "low")
{:ok, text} = GrokCliSdk.run("Reply with exactly: OK", options)
IO.puts(text)
```

`run/2` returns `{:ok, text}` on success or `{:error, %GrokCliSdk.Error{}}`
on failure. See [Error handling](guides/error-handling.md) for recovery options.

### Stream a response

`execute/2` starts Grok when you enumerate the stream. Print only assistant
deltas so the final snapshot does not repeat text you’ve already displayed.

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

  %GrokCliSdk.Types.ErrorEvent{message: message} ->
    IO.puts(:stderr, message)

  _event ->
    :ok
end)
```

Run the live version with `mix run examples/simple_stream.exs`.

The example reports the number of deltas, their arrival times, and whether
the assembled text matches the final result. Short answers such as counting
from 1 to 3 may arrive in a single burst.

## Models and reasoning effort

The `grok models` listing on December 25, 2026 marked `grok-4.7` as the
default. It also included `grok-4.6`, `grok-4.5`, and hosted models such as
`composer-2.5`. Check `GrokCliSdk.Models.list/0` for the models available
to your account. For Grok 4.7, `:reasoning_effort` accepts `low`, `medium`,
`high`, and `xhigh` and maps to `--reasoning-effort`.

## Workspaces and permissions

```elixir
options =
  GrokCliSdk.Options.new!(
    cwd: "/workspace/app",
    model: "grok-4.7",
    permission_mode: :plan
  )
```

`cwd` is the working directory for both the child process and Grok’s `--cwd` flag.

Use `permission_mode: :plan` to request a plan. In trusted automation,
`permission_mode: :bypass` passes `--always-approve`, which allows Grok to
proceed without asking for tool approval. The default is `:default`.
See [Options](guides/options.md) for tool restrictions and turn limits.

## Sessions

List saved sessions, then resume one by ID. Use
`GrokCliSdk.Session.continue_latest/2` to continue the most recent session.

```elixir
case GrokCliSdk.Session.list_sessions() do
  {:ok, [session | _]} ->
    GrokCliSdk.Session.resume_session(
      session.id,
      GrokCliSdk.Options.new!([]),
      "Continue with a one-sentence summary."
    )
    |> Enum.to_list()

  {:ok, []} ->
    []

  {:error, error} ->
    {:error, error}
end
```

## Authentication

If you’ve authenticated with `grok login`, you can omit `:api_key` and `:env`.
For standalone applications using an API key, read it in the application
and pass it to the SDK.

```elixir
options =
  GrokCliSdk.Options.new!(
    api_key: System.fetch_env!("XAI_API_KEY")
  )
```

The SDK passes `XAI_API_KEY` in the child’s environment and keeps it out of
the command line. You can also pass an `:env` map. Grok Build 2.0.25 accepts
the legacy `GROK_CODE_XAI_API_KEY` when `XAI_API_KEY` is unset. The credential
name remains `XAI_API_KEY` across changes to the platform’s branding.

In governed mode, `CliSubprocessCore.GovernedAuthority` supplies the launch
settings. The SDK rejects caller overrides for `:api_key`, `:cwd`, `:env`,
`:cli_command`, and `:execution_surface`.

See [Authentication](guides/authentication.md) and
[Governed Launch](guides/governed-launch.md).

## CLI features

- Inspect the CLI version, authenticated account (`whoami`), models and sessions
  with [command helpers](guides/authentication.md).
- List, enable, disable and authenticate [MCP servers](guides/mcp.md), or list their tools.
- Configure [timeouts, stderr buffering and batch launch spacing](guides/configuration.md).
- Use the same [Grok provider profile](guides/architecture.md) for standalone
  requests and [ASM sessions](guides/asm-integration.md).

## Event types

| Struct | Meaning |
| --- | --- |
| `GrokCliSdk.Types.InitEvent` | Grok `system/init` metadata such as session, model, and cwd |
| `GrokCliSdk.Types.MessageEvent` | User or assistant message content; assistant deltas set `delta?: true` |
| `GrokCliSdk.Types.ThinkingEvent` | Grok thinking/progress text when emitted |
| `GrokCliSdk.Types.ToolUseEvent` | Tool call name, call id, and input |
| `GrokCliSdk.Types.ToolResultEvent` | Tool call result payload |
| `GrokCliSdk.Types.ResultEvent` | Final status, stop reason, text, structured object, usage, and timing |
| `GrokCliSdk.Types.ErrorEvent` | Stream or CLI error projected into a typed event |

## Headless invocation

The SDK requests a stream of JSON events with the following command.

```bash
grok -p --output-format stream-json --include-partial-messages [options] "prompt text"
```

Grok takes the prompt as a positional argument. If it begins with a dash,
the SDK inserts `--` before it to prevent option parsing.

## ASM integration

`agent_session_manager` supports two ways to run Grok.

- `:core` uses `CliSubprocessCore.ProviderProfiles.Grok`
- `:sdk` uses `GrokCliSdk.Runtime.CLI` when `grok_cli_sdk` is present

See [ASM Integration](guides/asm-integration.md).

## Troubleshooting

| Symptom | Check |
| --- | --- |
| `grok` not found | Install the Grok CLI or pass `cli_command:` |
| Auth failure / exit 41 | Check `grok whoami` or the child process’s `XAI_API_KEY` |
| `--json-schema` refused | Grok Build 2.0.25 rejects schema constraints on Cursor-managed inference |
| Immediate exit in many concurrent runs | Reduce concurrency or use `spawn_stagger_ms` to space out launches in your application |
| Stream timeout | Increase `timeout_ms` on `GrokCliSdk.Options` |
| No assistant text from `run/2` | Inspect streaming events with `execute/2` and stderr diagnostics |

## Examples

From a checkout of this repository, run the complete example suite. Live examples use your Grok account.

```bash
bash examples/run_all.sh
```

The [examples guide](examples/README.md) covers each standalone example.
For ASM, see the [provider examples](https://github.com/nshkrdotcom/agent_session_manager/tree/main/examples).

## Grok roadmap

### Available in 0.5.0 with [Grok Build](https://github.com/xai-org/grok-build) 2.0.25

- Headless `stream-json` with incremental text, `grok-4.7`, and `--reasoning-effort`
- `--json-schema` structured output exposed as `ResultEvent.object`
- Headless `--tools`, `--disallowed-tools`, `--allow`, `--deny`, `--max-turns`
- Resume by ID or continue the latest SDK session. ASM supports exact continuation for `:grok`.

Grok Build 2.0.25 rejects `--json-schema` on unified logins using
Cursor-managed inference. Streaming, tools and resume still work. The
structured output example reports this limitation with exit code 20,
which the example runner counts as a skip.

### Deferred — Agent Client Protocol (ACP)

`grok agent stdio` uses a long-lived JSON-RPC session. Shared transport,
session lifecycle and permission handling belong in Core or a shared
protocol library. This SDK would adapt Grok-specific events and options.

### Planned CLI coverage

- `--prompt-file` and `--prompt-json`
- Optional `streaming-json` decoder beside the current `stream-json` parser
- MCP `add` / `remove` / `doctor`; sessions `search` / `delete`
- `--disable-web-search`, `--no-subagents`, `--agent`, `--agents`

### Outside the SDK’s scope

This project wraps the local CLI. The xAI Python and TypeScript model API SDKs,
cloud agents, and the Grok terminal UI are separate integrations.

## Guides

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
- [Examples](examples/README.md)
- [Grok roadmap](#grok-roadmap)
- [Changelog](CHANGELOG.md)
- [License](LICENSE)

## Links

- [Grok CLI](https://x.ai)
- [cli_subprocess_core](https://github.com/nshkrdotcom/cli_subprocess_core)
- [agent_session_manager](https://github.com/nshkrdotcom/agent_session_manager)

## Observing cleanup

Use `GrokCliSdk.execute_attempt/3` for a single-use stream or `GrokCliSdk.Runtime.CLI.start_attempt/2` for a session. A cancellation acknowledgment records a decision. A clean receipt confirms closure of the dedicated transport only. It cannot certify descendant or remote provider termination. Await the handle within 30 seconds of settlement.

## License

Licensed under the [MIT License](LICENSE).
