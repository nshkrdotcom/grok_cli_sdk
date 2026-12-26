alias GrokCliSdk.{GovernedLaunch, Options}

authority = [
  authority_ref: "authority://grok/example",
  credential_lease_ref: "lease://grok/example",
  connector_instance_ref: "connector-instance://grok/example",
  connector_binding_ref: "connector-binding://grok/example",
  provider_account_ref: "provider-account://grok/example",
  native_auth_assertion_ref: "native-auth://grok/example",
  target_ref: "target://grok/example",
  operation_policy_ref: "operation-policy://grok/example",
  command: "/authority/bin/grok",
  cwd: "/workspace",
  env: %{"XAI_API_KEY" => "materialized"},
  clear_env?: true
]

options = Options.new!(governed_authority: authority)

{:ok, invocation} = GovernedLaunch.invocation(["--version"], options)
IO.puts("governed_command=#{invocation.command}")
IO.puts("governed_cwd=#{invocation.cwd}")
IO.puts("governed_clear_env=#{inspect(invocation.clear_env?)}")

case Options.new(governed_authority: authority, cli_command: "grok") do
  {:error, error} -> IO.puts("smuggling_rejected=#{Exception.message(error)}")
  {:ok, _options} -> Mix.raise("expected governed cli_command smuggling rejection")
end
