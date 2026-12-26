# ASM Integration

`agent_session_manager` supports Grok as one of five CLI providers.
Choose the runtime with the `:lane` option.

| Lane | Runtime |
| --- | --- |
| `:core` | `CliSubprocessCore.ProviderProfiles.Grok` |
| `:sdk` | `GrokCliSdk.Runtime.CLI` |

## Dependency

Include both dependencies to use the SDK lane.

```elixir
[
  {:agent_session_manager, "~> 0.19.0"},
  {:grok_cli_sdk, "~> 0.6.0"}
]
```

## Start a Grok SDK Session

```elixir
{:ok, session} =
  ASM.start_session(
    provider: :grok,
    lane: :sdk,
    model: "grok-4.7",
    reasoning_effort: :low
  )

# When the application has finished using the session
ASM.stop_session(session)
```

## Grok Native Overrides

ASM manages shared settings such as the provider, working directory,
execution environment, permissions and `:output_schema`. The Grok
schema supports the following provider options.

- `mode`
- `sandbox`
- `approve_mcps`
- `worktree`
- `worktree_base`
- `skip_worktree_setup`
- `plugin_dirs`
- `headers`
- `max_turns`
- `tools`
- `disallowed_tools`
- `allow`
- `deny`
- `reasoning_effort`
- `model` and `allow_unknown_model`

For exact continuation, ASM passes the session ID to `--resume` on
both lanes. The SDK adapter forwards `:api_key` and `:env` from the
resolved runtime configuration. For a standalone ASM session, use
`:env` for explicit environment values. In governed mode, the authority
supplies credentials.

Native `--json-schema` is blocked on Grok Build 2.0 unified login when that
login uses Cursor-managed inference. ASM still forwards `:output_schema`.

There is no ASM `:workspace` key. Common `:cwd` maps to Grok `--cwd`.

## Examples

Run these commands from the `agent_session_manager` repository.

```bash
mix run --no-start examples/provider_grok_core_stream.exs -- --provider grok
mix run --no-start examples/provider_grok_sdk_stream.exs -- --provider grok --lane sdk
mix run --no-start examples/promotion_path/hybrid_asm_plus_grok.exs -- --provider grok --lane sdk
```
