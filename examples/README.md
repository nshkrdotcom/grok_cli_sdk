# Examples

Runnable examples for `grok_cli_sdk`. These examples exercise SDK-owned
surfaces directly. ASM examples stay in `agent_session_manager/examples`.

Prerequisites:

- Grok CLI (`grok`) installed and authenticated
- `mix deps.get`
- Configure provider credentials before running live examples.

Run one example:

```bash
mix run examples/simple_stream.exs
mix run examples/grok_4_7_low.exs
mix run examples/model_selection.exs -- --model grok-4.7 --effort low
```

Live examples default to `grok-4.7` and `--reasoning-effort low`.
`simple_stream.exs` writes each text delta immediately. It prints the time
to the first and last deltas and checks that the assembled text matches
the final result. The answer appears once, even when the CLI sends a snapshot.
`structured_output.exs` requests `--json-schema` and reads
`ResultEvent.object`. Grok Build 2.0.25 rejects `--json-schema` on unified logins
using Cursor-managed inference. The example reports the block and exits 20 so
`run_all.sh` skips it. `headless_tools.exs` exercises
`--tools`, `--disallowed-tools`, `--allow`, `--deny`, and `--max-turns`.
`session_resume_continue.exs` resumes a live session by id.

Run all examples:

```bash
bash examples/run_all.sh
```

Run one example through the runner:

```bash
bash examples/run_all.sh simple_stream
bash examples/run_all.sh promotion_path/sdk_direct_grok --cwd /repo
```

Shared flags:

- `--cwd <path>`
- `--cli-command <path>`
- `--model <id>`
- `--effort <level>` (`--reasoning-effort` is accepted as the same flag)
- `--prompt <text>`
- `--danger-full-access`
- `--ssh-host <host>`
- `--ssh-user <user>`
- `--ssh-port <port>`
- `--ssh-identity-file <path>`

SSH flags are parsed consistently, but the default runner does not include a
remote-only example. Passing `--ssh-host` routes examples through the shared
`execution_surface` option.

## Inventory

| Example | SDK surface |
| --- | --- |
| `simple_stream.exs` | Live `GrokCliSdk.execute/2` stream that prints text as it arrives and verifies the final answer |
| `sync_run.exs` | `GrokCliSdk.run/2` blocking API on `grok-4.7` low |
| `grok_4_7_low.exs` | Live Grok CLI run pinned to `grok-4.7` and `--reasoning-effort low` |
| `structured_output.exs` | Live `--json-schema` run that reads `ResultEvent.object`, or skips with exit 20 when the current login blocks the flag |
| `headless_tools.exs` | Live headless tool allowlist, denylist, permission rules, and `--max-turns` |
| `model_selection.exs` | `GrokCliSdk.Models`, model validation, `--model` rendering |
| `mode_agent_plan_ask.exs` | `Options.mode` rendering |
| `permission_and_trust.exs` | permission mode and trust flag rendering |
| `session_resume_continue.exs` | Live session list plus resume-by-id continuation |
| `typed_events_tooling.exs` | typed event parsing for init/message/thinking/tool/result events |
| `mcp_helpers.exs` | `GrokCliSdk.MCP.list/1` and `approve_mcps` rendering |
| `worktree_options.exs` | worktree flags and temp git workspace setup |
| `plugin_dirs_and_headers.exs` | plugin directory and header rendering |
| `configuration_stagger.exs` | spawn stagger config and repeated live calls |
| `governed_launch_demo.exs` | governed launch and rejection of unauthorized overrides |
| `error_handling.exs` | validation and command-resolution errors |
| `command_module.exs` | `GrokCliSdk.Command.version/1` |
| `options_schema.exs` | `GrokCliSdk.Options` schema success/failure |
| `env_api_key.exs` | env/API-key materialization without argv leakage |
| `promotion_path/sdk_direct_grok.exs` | SDK-only promotion path, no ASM imports |

Skip exit code `20` is used when native `--json-schema` is blocked on the
Cursor-managed inference path in Grok Build 2.0.25. Other examples should pass when the
local Grok CLI is available and authenticated.
