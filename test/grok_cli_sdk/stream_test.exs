defmodule GrokCliSdk.StreamTest do
  use ExUnit.Case, async: true

  alias GrokCliSdk.{Options, Stream}
  alias GrokCliSdk.Types.{ErrorEvent, ResultEvent}

  test "execute/2 streams from a stub Grok CLI" do
    script =
      GrokCliSdk.TestSupport.executable_script!("""
      cat "#{GrokCliSdk.TestSupport.fixture_path("simple_response.jsonl")}"
      """)

    events =
      "ignored"
      |> Stream.execute(%Options{cli_command: script, timeout_ms: 1_000})
      |> Enum.to_list()

    assert Enum.any?(events, &match?(%ResultEvent{result: "GROK_OK"}, &1))
  end

  test "execute/2 emits a structured start failure" do
    [event] =
      "ignored"
      |> Stream.execute(%Options{cli_command: "/not/a/real/agent", timeout_ms: 10})
      |> Enum.to_list()

    assert %ErrorEvent{code: "stream_start_failed"} = event
  end
end
