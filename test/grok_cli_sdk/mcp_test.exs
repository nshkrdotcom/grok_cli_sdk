defmodule GrokCliSdk.MCPTest do
  use ExUnit.Case, async: true

  alias GrokCliSdk.MCP

  test "MCP wrappers build Grok subcommands" do
    capture = Path.join(GrokCliSdk.TestSupport.tmp_dir!("grok-mcp"), "argv")

    script =
      GrokCliSdk.TestSupport.executable_script!("""
      printf '%s\\n' "$@" > "#{capture}"
      printf 'ok\\n'
      """)

    assert {:ok, "ok"} = MCP.enable("server-a", cli_command: script)
    assert File.read!(capture) == "mcp\nenable\nserver-a\n"

    assert {:ok, "ok"} = MCP.list_tools("server-a", cli_command: script)
    assert File.read!(capture) == "mcp\nlist-tools\nserver-a\n"
  end
end
