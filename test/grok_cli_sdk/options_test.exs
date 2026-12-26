defmodule GrokCliSdk.OptionsTest do
  use ExUnit.Case, async: true

  alias GrokCliSdk.Options

  test "new/1 normalizes Grok-native options" do
    assert {:ok, %Options{} = opts} =
             Options.new(
               model: "grok-4.7",
               mode: "ask",
               permission_mode: "bypass",
               cwd: "/tmp/work",
               api_key: "secret",
               plugin_dirs: ["plugins"],
               headers: ["X-Test: 1"]
             )

    assert opts.mode == :ask
    assert opts.permission_mode == :bypass
    assert opts.cwd == "/tmp/work"
    assert opts.api_key == "secret"
  end

  test "new/1 resolves grok-4.7 reasoning effort onto the model payload" do
    assert {:ok, %Options{} = opts} =
             Options.new(model: "grok-4.7", reasoning_effort: :low)

    assert opts.model == "grok-4.7"
    assert opts.reasoning_effort == "low"
    assert opts.model_payload.reasoning == "low"
  end

  test "new/1 rejects a reasoning effort the selected model does not declare" do
    assert {:error, %ArgumentError{}} =
             Options.new(model: "composer-2.5", reasoning_effort: "low")
  end

  test "workspace is not an SDK option" do
    assert {:error, %KeyError{key: :workspace}} = Options.new(workspace: "/tmp/not-allowed")
  end

  test "validate! rejects invalid permission modes" do
    assert_raise ArgumentError, ~r/permission_mode/, fn ->
      Options.validate!(%Options{permission_mode: :everything})
    end
  end

  test "new/1 accepts structured-output and headless tool controls" do
    schema = %{
      "type" => "object",
      "properties" => %{"answer" => %{"type" => "string"}},
      "required" => ["answer"]
    }

    assert {:ok, %Options{} = opts} =
             Options.new(
               output_schema: schema,
               max_turns: 2,
               tools: ["read_file", "grep"],
               disallowed_tools: ["web_search"],
               allow: ["Bash(echo*)"],
               deny: ["Bash(rm*)"]
             )

    assert opts.output_schema == schema
    assert opts.max_turns == 2
    assert opts.tools == ["read_file", "grep"]
    assert opts.disallowed_tools == ["web_search"]
    assert opts.allow == ["Bash(echo*)"]
    assert opts.deny == ["Bash(rm*)"]
  end

  test "new/1 rejects a non-map output schema" do
    assert {:error, %ArgumentError{}} = Options.new(output_schema: "not-a-schema")
  end
end
