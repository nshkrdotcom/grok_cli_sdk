defmodule GrokCliSdkTest do
  use ExUnit.Case, async: true

  alias GrokCliSdk.Options
  alias GrokCliSdk.Types.{MessageEvent, ResultEvent}

  test "execute/2 and run/2 are exposed" do
    assert Code.ensure_loaded?(GrokCliSdk)
    assert Code.ensure_loaded?(GrokCliSdk.Application)
    assert %Options{} = %Options{}
  end

  test "run/2 returns final result from streamed Grok events" do
    script =
      GrokCliSdk.TestSupport.executable_script!("""
      cat "#{GrokCliSdk.TestSupport.fixture_path("simple_response.jsonl")}"
      """)

    assert {:ok, "GROK_OK"} =
             GrokCliSdk.run("ignored", %Options{cli_command: script, timeout_ms: 1_000})
  end

  test "execute/2 projects message and result events" do
    script =
      GrokCliSdk.TestSupport.executable_script!("""
      cat "#{GrokCliSdk.TestSupport.fixture_path("simple_response.jsonl")}"
      """)

    events =
      "ignored"
      |> GrokCliSdk.execute(%Options{cli_command: script, timeout_ms: 1_000})
      |> Enum.to_list()

    assert Enum.any?(events, &match?(%MessageEvent{content: "GROK", delta?: true}, &1))
    assert Enum.any?(events, &match?(%ResultEvent{result: "GROK_OK"}, &1))
  end
end
