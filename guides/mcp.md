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

`approve_mcps` is a Grok-slot option. In ASM it belongs in the Grok
provider options or native override boundary, not in common provider-agnostic
options. The installed Grok CLI still accepts `--approve-mcps`.

## Command Options

MCP helpers accept the same command options as `GrokCliSdk.Command.run/2`,
including `:timeout`, `:cli_command`, and governed authority options.
