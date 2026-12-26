defmodule GrokCliSdk.ArgBuilderTest do
  use ExUnit.Case, async: true

  alias CliSubprocessCore.ProviderProfiles.Grok, as: CoreGrok
  alias GrokCliSdk.{ArgBuilder, Options}

  test "build_args/2 matches the core Grok provider profile argv contract" do
    opts =
      %Options{
        model: "grok-4.7",
        mode: :ask,
        cwd: "/tmp/work",
        permission_mode: :bypass,
        continue: true,
        sandbox: "enabled",
        approve_mcps: true,
        worktree: "feature-x",
        worktree_base: "main",
        skip_worktree_setup: true,
        plugin_dirs: ["plugins/a", "plugins/b"],
        headers: [{"X-Test", "1"}],
        output_schema: %{
          "type" => "object",
          "properties" => %{"answer" => %{"type" => "string"}},
          "required" => ["answer"]
        },
        max_turns: 2,
        tools: ["read_file", "grep"],
        disallowed_tools: ["web_search"],
        allow: ["Bash(echo*)"],
        deny: ["Bash(rm*)"]
      }
      |> Options.validate!()

    prompt = "Reply exactly once"

    assert {:ok, core_invocation} =
             CoreGrok.build_invocation(
               prompt: prompt,
               cli_path: "grok",
               model: opts.model,
               mode: opts.mode,
               cwd: opts.cwd,
               permission_mode: opts.permission_mode,
               continue: opts.continue,
               sandbox: opts.sandbox,
               approve_mcps: opts.approve_mcps,
               worktree: opts.worktree,
               worktree_base: opts.worktree_base,
               skip_worktree_setup: opts.skip_worktree_setup,
               plugin_dirs: opts.plugin_dirs,
               headers: opts.headers,
               output_schema: opts.output_schema,
               max_turns: opts.max_turns,
               tools: opts.tools,
               disallowed_tools: opts.disallowed_tools,
               allow: opts.allow,
               deny: opts.deny
             )

    assert ArgBuilder.build_args(opts, prompt) == core_invocation.args
  end

  test "build_args/2 emits --reasoning-effort from the resolved model payload" do
    opts = Options.new!(model: "grok-4.7", reasoning_effort: :low, permission_mode: :bypass)
    prompt = "What is the capital of France?"

    assert {:ok, core_invocation} =
             CoreGrok.build_invocation(
               prompt: prompt,
               cli_path: "grok",
               model_payload: opts.model_payload,
               permission_mode: opts.permission_mode
             )

    args = ArgBuilder.build_args(opts, prompt)
    assert args == core_invocation.args
    assert Enum.chunk_every(args, 2, 1, :discard) |> Enum.member?(["--model", "grok-4.7"])

    assert Enum.chunk_every(args, 2, 1, :discard)
           |> Enum.member?(["--reasoning-effort", "low"])
  end

  test "keeps option-like prompts positional on both launch paths" do
    for prompt <- ["--always-approve", "-v", "---\ntext"] do
      assert {:ok, command} = CoreGrok.build_invocation(command: "grok", prompt: prompt)
      args = ArgBuilder.build_args(%Options{}, prompt)
      assert args == command.args
      assert Enum.take(args, -2) == ["--", prompt]
    end
  end

  test "does not put api keys on argv" do
    opts = Options.validate!(%Options{api_key: "secret"})
    args = ArgBuilder.build_args(opts, "Hi")

    refute "secret" in args
    assert List.last(args) == "Hi"
  end
end
