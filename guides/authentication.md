# Authentication

Standalone applications can use a CLI login or provide an API key.
For governed launches, `CliSubprocessCore.GovernedAuthority` supplies
the command, working directory, environment and credentials.

The library does not call `System.get_env/1` from `lib/**`. Environment lookup
belongs at the application boundary.

## Standalone

```elixir
options =
  GrokCliSdk.Options.new!(
    api_key: System.fetch_env!("XAI_API_KEY")
  )
```

`api_key` becomes `XAI_API_KEY` in the child process environment. It is never
placed on the command line. A nonempty `:api_key` overrides the same key
in `:env`. Among environment variables, Grok Build 2.0.25 reads `XAI_API_KEY` first, then legacy
`GROK_CODE_XAI_API_KEY`. The SpaceXAI and SpaceXSI branding changes did
not change the variable to `SPACEXSI_API_KEY`. Use `XAI_API_KEY` with
an `xai-` key from [the API console](https://console.x.ai).

The CLI selects the active login. Supplying an environment variable
does not guarantee that a saved login will be overridden. Check
`grok whoami` and `grok models` when diagnosing authentication.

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

The application supplies the credential as `token` and the references
that identify the authorized request. Replace the sample references and
absolute paths with values from your deployment. Keep the token and the
resulting launch environment out of logs.

```elixir
{:ok, authority} =
  CliSubprocessCore.GovernedAuthority.new(
    authority_ref: "authority://grok/example",
    credential_lease_ref: "lease://grok/example",
    connector_instance_ref: "connector-instance://grok/example",
    connector_binding_ref: "connector-binding://grok/example",
    provider_account_ref: "provider-account://grok/example",
    native_auth_assertion_ref: "native-auth://grok/example",
    target_ref: "target://grok/example",
    operation_policy_ref: "operation-policy://grok/example",
    command: "/opt/grok/bin/grok",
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
