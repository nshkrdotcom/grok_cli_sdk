Code.require_file("support/example_helper.exs", __DIR__)

alias GrokCliSdk.Examples.Helper

config = Helper.parse!()
Helper.print_header("headless_tools", config)

attrs = [
  tools: ["read_file", "grep", "list_dir"],
  disallowed_tools: ["web_search"],
  allow: ["Read(*)"],
  deny: ["Bash(rm*)"],
  max_turns: 2
]

args = Helper.render_args(config, attrs, "Tools render")
Helper.assert_arg_pair(args, "--tools", "read_file,grep,list_dir")
Helper.assert_arg_pair(args, "--disallowed-tools", "web_search")
Helper.assert_arg_pair(args, "--allow", "Read(*)")
Helper.assert_arg_pair(args, "--deny", "Bash(rm*)")
Helper.assert_arg_pair(args, "--max-turns", "2")

Helper.assert_exact_text(
  GrokCliSdk.run(
    "Reply with exactly: GROK_TOOLS_OK. Do not edit files.",
    Helper.options(config, attrs)
  ),
  "GROK_TOOLS_OK",
  "tools_text"
)
