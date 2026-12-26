# Provider Behavior Manifest

Behavior evidence for `cursor_cli_sdk` and the Grok CLI (`grok`) on the
`:cursor` provider slot.

| Surface | Evidence |
| --- | --- |
| CLI command | `grok` resolved through `CliSubprocessCore.ProviderCLI` or explicit `cli_command` |
| Headless stream command | `grok -p --output-format stream-json --include-partial-messages <prompt>` |
| Prompt placement | Positional final argv element; no `--prompt` flag |
| Workspace placement | `Options.cwd` maps to process cwd and `--cwd <cwd>` |
| Auth placement | `Options.api_key` materializes `XAI_API_KEY` in env; never argv |
| Governed auth | `CliSubprocessCore.GovernedAuthority` owns env and placement |
| Parser source | `CliSubprocessCore.ProviderProfiles.Cursor` |
| Init event | Grok `system/init` projects to `CursorCliSdk.Types.InitEvent` |
| Assistant deltas | Partial output projects to `MessageEvent` with `delta?: true` |
| Final snapshot | Core profile tags final snapshots to avoid duplicate accumulated text |
| Tool events | Tool use and result project to typed SDK events |
| Result event | Final status, stop reason, result text, usage, and duration project to `ResultEvent` |
| Error event | CLI/runtime errors project to `ErrorEvent` or `%CursorCliSdk.Error{}` |
| Fixture coverage | `test/support/fixtures/simple_response.jsonl`, `tool_use_response.jsonl` |
| Governed launch | `CursorCliSdk.GovernedLaunch` rejects caller command, cwd, env, api key, and execution surface overrides |
| MCP | `CursorCliSdk.MCP` wraps `grok mcp ...` commands |
| Models | `CursorCliSdk.Models` wraps and parses `grok models` |
| Sessions | `CursorCliSdk.Session` wraps list, resume, and continue helpers |
| Live gate | `mix test.live`, `examples/simple_stream.exs`, `examples/grok_4_7_low.exs`, `examples/promotion_path/sdk_direct_cursor.exs` |

## Flags Claimed By SDK Docs

| Flag | Source |
| --- | --- |
| `-p` | Core Cursor profile invocation tests |
| `--output-format stream-json` | Core Cursor profile invocation tests |
| `--include-partial-messages` | Core Cursor profile invocation tests |
| `--cwd <cwd>` | SDK/core invocation contract tests |
| `--model <model>` | SDK ArgBuilder tests |
| `--reasoning-effort <effort>` | SDK ArgBuilder tests and `examples/grok_4_7_low.exs` |
| `--resume <session_id>` | SDK ArgBuilder and session tests |
| `--mode <mode>` | SDK ArgBuilder tests |
| `--always-approve` | `CliSubprocessCore.ProviderFeatures.permission_args(:cursor, :bypass)` |
| `--permission-mode plan` | `CliSubprocessCore.ProviderFeatures.permission_args(:cursor, :plan)` |
| `--approve-mcps` | SDK ArgBuilder and MCP docs |
| `--sandbox <value>` | SDK ArgBuilder tests |
| `--worktree` / `--worktree <value>` | SDK ArgBuilder tests |
| `--worktree-ref <ref>` | SDK ArgBuilder tests |
| `--skip-worktree-setup` | SDK ArgBuilder tests |
| `--plugin-dir <path>` | SDK ArgBuilder tests |
| `--header <header>` | SDK ArgBuilder tests |

## Live Evidence

| Command | Result |
| --- | --- |
| `mix test.live` | Run during the 2026-12-25 Grok retarget |
