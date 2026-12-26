# Options

`GrokCliSdk.Options` is the typed input for streaming and synchronous Grok
invocations.

```elixir
options =
  GrokCliSdk.Options.new!(
    cwd: "/workspace/app",
    model: "grok-4.7",
    reasoning_effort: :low,
    mode: :ask,
    permission_mode: :bypass,
    approve_mcps: true
  )
```

## Core Fields

| Field | Meaning |
| --- | --- |
| `:cli_command` | Optional command path. Defaults to provider resolution for `grok`. |
| `:cwd` | Process cwd and Grok `--cwd <cwd>`. This is the only workspace field. |
| `:model` | Model name passed as `--model`. |
| `:reasoning_effort` | Reasoning effort passed as `--reasoning-effort`. Allowed values come from the selected model's catalog entry. |
| `:api_key` | Materialized as `XAI_API_KEY` in the child env, never argv. The CLI also accepts legacy `GROK_CODE_XAI_API_KEY` when `XAI_API_KEY` is unset. |
| `:env` | Additional child environment map for standalone runs. |
| `:timeout_ms` | Stream receive timeout. |
| `:max_stderr_buffer_bytes` | Tail buffer size for stderr diagnostics. |

## Grok Native Fields

| Field | CLI behavior |
| --- | --- |
| `:mode` | Use `:ask` or `:plan` to set `--mode`. The default `:agent` omits the flag. |
| `:permission_mode` | Provider permission posture. `:bypass` maps to `--always-approve`; `:plan` maps to `--permission-mode plan`. |
| `:trust` | Compatibility option. The Grok argv builder does not emit `--trust`. |
| `:output_format` | Defaults to `stream-json`. |
| `:stream_partial_output` | Emits `--include-partial-messages` when true. |
| `:resume` | Emits `--resume <session_id>`. |
| `:continue` | Emits `--continue` to continue the latest session. |
| `:sandbox` | A string sets `--sandbox <value>`. `true` sends `--sandbox enabled`. `false` and `nil` omit the flag. |
| `:approve_mcps` | Emits `--approve-mcps`. |
| `:worktree` | Emits `--worktree` or `--worktree <value>`. |
| `:worktree_base` | Emits `--worktree-ref <ref>`. |
| `:skip_worktree_setup` | Emits `--skip-worktree-setup`. |
| `:plugin_dirs` | Repeated `--plugin-dir <path>`. |
| `:headers` | Repeated `--header <header>`. |
| `:output_schema` | JSON Schema map emitted as inline `--json-schema`. The conforming object is `ResultEvent.object`. Native `--json-schema` is blocked on Grok Build 2.0 unified login when that login uses Cursor-managed inference. |
| `:max_turns` | Emits `--max-turns <n>` for a positive integer. |
| `:tools` | Comma-joined `--tools` allowlist of built-in tool ids. |
| `:disallowed_tools` | Comma-joined `--disallowed-tools` denylist. |
| `:allow` | Repeated `--allow <rule>` permission allow rules. |
| `:deny` | Repeated `--deny <rule>` permission deny rules. |

## Operational mode and permissions

`:ask` is an operational mode, not a permission mode:

```elixir
GrokCliSdk.Options.new!(mode: :ask, permission_mode: :default)
```

Use bypass only when you intend to approve tool actions automatically.

```elixir
GrokCliSdk.Options.new!(permission_mode: :bypass)
```

## Governed Fields

`governed_authority` switches the SDK into governed launch mode. In that mode
caller-owned launch placement is rejected:

- `:api_key`
- `:cli_command`
- `:cwd`
- `:env`
- non-empty `:execution_surface`

See [Governed Launch](governed-launch.md).
