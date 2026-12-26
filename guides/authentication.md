# Authentication

The SDK supports two authentication postures:

- standalone: application code supplies env materialization explicitly
- governed: a `CliSubprocessCore.GovernedAuthority` supplies command, cwd, env, and credential materialization

The library does not call `System.get_env/1` from `lib/**`. Environment lookup
belongs at the application boundary.

## Standalone

```elixir
options =
  GrokCliSdk.Options.new!(
    api_key: System.fetch_env!("XAI_API_KEY"),
    permission_mode: :bypass
  )
```

`api_key` becomes `XAI_API_KEY` in the child process environment. It is never
placed in argv. The installed Grok CLI reads `XAI_API_KEY` first, then legacy
`GROK_CODE_XAI_API_KEY`. Current public docs brand the platform SpaceXSI, and
an earlier interim brand was SpaceXAI. The credential name stayed
`XAI_API_KEY`. Keys still come from `console.x.ai` and still start with
`xai-`. There is no `SPACEXSI_API_KEY`.

You may also provide an explicit env map:

```elixir
GrokCliSdk.Options.new!(
  env: %{"XAI_API_KEY" => System.fetch_env!("XAI_API_KEY")}
)
```

## CLI Login

If the local Grok CLI is already authenticated, omit `api_key` and `env`.
The child process inherits the surrounding process environment according to the
underlying command transport. Run `grok login` on the target host when needed.

## Governed

Governed launch rejects caller-owned auth and placement fields:

```elixir
authority =
  CliSubprocessCore.GovernedAuthority.new!(
    command: "grok",
    cwd: "/workspace/app",
    env: %{"XAI_API_KEY" => token},
    clear_env?: true
  )

options = GrokCliSdk.Options.new!(governed_authority: authority)
```

When `governed_authority` is present, do not also set `api_key`, `env`, `cwd`,
`cli_command`, or `execution_surface`.

## Exit Codes

`GrokCliSdk.Error.from_exit_code/1` maps known CLI exits:

| Exit | Kind |
| --- | --- |
| `41` | `:auth_error` |
| `42` | `:input_error` |
| `52` | `:config_error` |
| `130` | `:user_cancelled` |

Other non-zero exits become `:command_failed` or runtime-specific failures.
