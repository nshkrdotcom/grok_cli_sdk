# Governed Launch

Governed launch lets an owner process decide command, cwd, environment, and
execution surface. The SDK validates that prompt callers cannot override those
launch boundaries.

## Authority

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

options =
  GrokCliSdk.Options.new!(
    governed_authority: authority
  )
```

## Rejected Option Fields

The authority controls launch settings. Leave the following fields at their defaults.

- `:api_key`
- `:cli_command`
- `:cwd`
- `:env`
- `:execution_surface`

The SDK also rejects nonempty `model_payload.env_overrides`.

## Rejected Command Fields

`GrokCliSdk.Command.run/2` rejects these command options in governed mode:

- `:api_key`
- `:cd`
- `:clear_env`
- `:clear_env?`
- `:cli_command`
- `:cli_path`
- `:command`
- `:command_spec`
- `:cwd`
- `:env`
- `:executable`
- `:execution_surface`

## Invocation

In governed mode, `GrokCliSdk.GovernedLaunch.invocation/2` renders the Grok
argv but gets command placement from the authority:

```elixir
{:ok, command} =
  GrokCliSdk.GovernedLaunch.invocation(
    ["-p", "--output-format", "stream-json", "Hello"],
    options
  )
```

Use this in owner frameworks that need to audit command placement before
launching.
