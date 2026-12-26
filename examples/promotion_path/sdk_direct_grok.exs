Code.require_file("../support/example_helper.exs", __DIR__)

alias GrokCliSdk.Examples.Helper

config = Helper.parse!()
Helper.print_header("promotion_path/sdk_direct_grok", config)

Helper.assert_exact_text(
  GrokCliSdk.run("Reply with exactly: GROK_SDK_DIRECT_OK", Helper.options(config)),
  "GROK_SDK_DIRECT_OK",
  "sdk_direct_text"
)
