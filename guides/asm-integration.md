# ASM Integration

`agent_session_manager` registers Grok as the fifth provider and can run it
through two lanes.

| Lane | Runtime |
| --- | --- |
| `:core` | `CliSubprocessCore.ProviderProfiles.Grok` |
| `:sdk` | `GrokCliSdk.Runtime.CLI` |

## Dependency

ASM activates the SDK lane when `grok_cli_sdk` is present:

```elixir
{:grok_cli_sdk, "~> 0.5.0"}
```

## Start a Grok SDK Session

```elixir
{:ok, session} =
  ASM.start_session(
    provider: :grok,
    lane: :sdk,
    permission_mode: :bypass
  )
```

## Grok Native Overrides

ASM common options own provider, cwd, model, auth materialization, execution
surface, and permission posture. Grok-specific settings flow through
`ASM.Options.Grok` and the provider SDK extension boundary:

- `mode`
- `sandbox`
- `approve_mcps`
- `worktree`
- `worktree_base`
- `skip_worktree_setup`
- `plugin_dirs`
- `headers`
- `output_schema`
- `max_turns`
- `tools`
- `disallowed_tools`
- `allow`
- `deny`
- `reasoning_effort`
- `api_key` and `env`
- exact continuation through `--resume`

Native `--json-schema` is blocked on Grok Build 2.0 unified login when that
login uses Cursor-managed inference. ASM still forwards `:output_schema`.

There is no ASM `:workspace` key. Common `:cwd` maps to Grok `--cwd`.

## Examples

```bash
mix run --no-start examples/provider_grok_core_stream.exs -- --provider grok
mix run --no-start examples/provider_grok_sdk_stream.exs -- --provider grok --lane sdk
mix run --no-start examples/promotion_path/hybrid_asm_plus_grok.exs -- --provider grok --lane sdk
```
