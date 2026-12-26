defmodule GrokCliSdk.StreamTest do
  use ExUnit.Case, async: true

  alias GrokCliSdk.{Options, Stream}
  alias GrokCliSdk.Types.{ErrorEvent, ResultEvent}

  test "early halt cancels a dedicated transport while a full run completes" do
    fixture = GrokCliSdk.TestSupport.fixture_path("simple_response.jsonl")

    for {cmd, decision} <- [
          {"head -n 1 #{fixture}; exec sleep 30", :cancelled},
          {"cat #{fixture}", :completed}
        ] do
      opts = %Options{
        cli_command: GrokCliSdk.TestSupport.executable_script!(cmd),
        timeout_ms: 2000
      }

      {:ok, stream, h} = GrokCliSdk.execute_attempt("ignored", opts)
      events = if decision == :cancelled, do: Enum.take(stream, 1), else: Enum.to_list(stream)
      assert events != []

      assert {:ok, %{decision: ^decision, cleanup: %{status: :clean}}} =
               CliSubprocessCore.Attempt.await(h)
    end
  end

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
