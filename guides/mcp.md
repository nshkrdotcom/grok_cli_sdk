# MCP

`GrokCliSdk.MCP` wraps the Grok CLI `mcp` command group.

```elixir
{:ok, servers} = GrokCliSdk.MCP.list()
{:ok, _} = GrokCliSdk.MCP.enable("server-name")
{:ok, _} = GrokCliSdk.MCP.list_tools("server-name")
```

## Approving MCPs for Headless Runs

Prompt execution can pass `--approve-mcps`:

```elixir
GrokCliSdk.run(
  "Use the configured MCP if needed.",
  GrokCliSdk.Options.new!(approve_mcps: true, permission_mode: :bypass)
)
```

Grok Build 2.0.25 accepts `--approve-mcps`. Use this option only with
trusted servers. The example also enables automatic approval for tools.
In ASM, set `:approve_mcps` in the Grok provider options.

Use `GrokCliSdk.MCP.login/1` to authenticate a server or
`GrokCliSdk.MCP.disable/1` to disable one. The helpers return CLI output
as text.

## Command Options

MCP helpers accept the same command options as `GrokCliSdk.Command.run/2`,
including `:timeout`, `:cli_command`, and governed authority options.
