# Provider Behavior Manifest

Behavior evidence for `grok_cli_sdk` and the Grok CLI (`grok`) on the
`:grok` provider slot.

| Surface | Evidence |
| --- | --- |
| CLI command | `grok` resolved through `CliSubprocessCore.ProviderCLI` or explicit `cli_command` |
| Headless stream command | `grok -p --output-format stream-json --include-partial-messages <prompt>` |
| Prompt placement | Positional final argv element; no `--prompt` flag |
| Workspace placement | `Options.cwd` maps to process cwd and `--cwd <cwd>` |
| Auth placement | `Options.api_key` materializes `XAI_API_KEY` in env; never argv |
| Governed auth | `CliSubprocessCore.GovernedAuthority` owns env and placement |
| Parser source | `CliSubprocessCore.ProviderProfiles.Grok` |
| Init event | Grok `system/init` projects to `GrokCliSdk.Types.InitEvent` |
| Assistant deltas | Partial output projects to `MessageEvent` with `delta?: true` |
| Final snapshot | Core profile tags final snapshots to avoid duplicate accumulated text |
| Tool events | Tool use and result project to typed SDK events |
| Result event | Final status, stop reason, result text, usage, duration, and `structured_output` project to `ResultEvent` |
| Error event | CLI/runtime errors project to `ErrorEvent` or `%GrokCliSdk.Error{}` |
| Fixture coverage | `test/support/fixtures/simple_response.jsonl`, `tool_use_response.jsonl` |
| Governed launch | `GrokCliSdk.GovernedLaunch` rejects caller command, cwd, env, api key, and execution surface overrides |
| MCP | `GrokCliSdk.MCP` wraps `grok mcp ...` commands |
| Models | `GrokCliSdk.Models` wraps and parses `grok models` |
| Sessions | `GrokCliSdk.Session` wraps list, resume, and continue helpers |
| Live gate | `mix test.live`, `examples/simple_stream.exs`, `examples/grok_4_7_low.exs`, `examples/promotion_path/sdk_direct_grok.exs` |

## Flags Claimed By SDK Docs

| Flag | Source |
| --- | --- |
| `-p` | Core Grok profile invocation tests |
| `--output-format stream-json` | Core Grok profile invocation tests |
| `--include-partial-messages` | Core Grok profile invocation tests |
| `--cwd <cwd>` | SDK/core invocation contract tests |
| `--model <model>` | SDK ArgBuilder tests |
| `--reasoning-effort <effort>` | SDK ArgBuilder tests and `examples/grok_4_7_low.exs` |
| `--resume <session_id>` | SDK ArgBuilder and session tests |
| `--mode <mode>` | SDK ArgBuilder tests |
| `--always-approve` | `CliSubprocessCore.ProviderFeatures.permission_args(:grok, :bypass)` |
| `--permission-mode plan` | `CliSubprocessCore.ProviderFeatures.permission_args(:grok, :plan)` |
| `--approve-mcps` | SDK ArgBuilder and MCP docs |
| `--sandbox <value>` | SDK ArgBuilder tests |
| `--worktree` / `--worktree <value>` | SDK ArgBuilder tests |
| `--worktree-ref <ref>` | SDK ArgBuilder tests |
| `--skip-worktree-setup` | SDK ArgBuilder tests |
| `--plugin-dir <path>` | SDK ArgBuilder tests |
| `--header <header>` | SDK ArgBuilder tests |
| `--json-schema <schema>` | SDK ArgBuilder tests and `examples/structured_output.exs`. Native live use is blocked on Grok Build 2.0 unified login when that login uses Cursor-managed inference. |
| `--max-turns <n>` | SDK ArgBuilder tests and `examples/headless_tools.exs` |
| `--tools <ids>` | SDK ArgBuilder tests and `examples/headless_tools.exs` |
| `--disallowed-tools <ids>` | SDK ArgBuilder tests and `examples/headless_tools.exs` |
| `--allow <rule>` / `--deny <rule>` | SDK ArgBuilder tests and `examples/headless_tools.exs` |

## Live Evidence

| Command | Result |
| --- | --- |
| `mix test.live` | Live Grok CLI gate |
| `examples/simple_stream.exs` | Assistant deltas arrive before the final snapshot |
| `examples/grok_4_7_low.exs` | Live `grok-4.7` / `low` run |
| `examples/headless_tools.exs` | Live tool allowlist, denylist, and `--max-turns` |
| `examples/session_resume_continue.exs` | Live resume by session id |
| `examples/structured_output.exs` | Emits `--json-schema`; skips with exit 20 when this login blocks the flag |
| `bash examples/run_all.sh` | 19 pass / 1 skip / 0 fail on 2026-12-25 |
