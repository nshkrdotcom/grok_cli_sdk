defmodule GrokCliSdk.TypesTest do
  use ExUnit.Case, async: true

  alias GrokCliSdk.Types

  alias GrokCliSdk.Types.{
    InitEvent,
    MessageEvent,
    ResultEvent,
    ThinkingEvent,
    ToolResultEvent,
    ToolUseEvent
  }

  test "parse_event/1 projects simple fixture lines" do
    events =
      "simple_response.jsonl"
      |> GrokCliSdk.TestSupport.fixture_path()
      |> File.stream!([], :line)
      |> Enum.flat_map(fn line ->
        {:ok, projected} = Types.parse_event(String.trim_trailing(line, "\n"))
        projected
      end)

    assert Enum.any?(events, &match?(%InitEvent{session_id: "grok-session-test"}, &1))
    assert Enum.any?(events, &match?(%MessageEvent{content: "GROK", delta?: true}, &1))

    assert Enum.any?(
             events,
             &match?(%MessageEvent{content: "GROK_OK"}, &1)
           )

    assert Enum.any?(events, &match?(%ResultEvent{result: "GROK_OK"}, &1))
  end

  test "parse_event/1 projects tool fixture lines" do
    events =
      "tool_use_response.jsonl"
      |> GrokCliSdk.TestSupport.fixture_path()
      |> File.stream!([], :line)
      |> Enum.flat_map(fn line ->
        {:ok, projected} = Types.parse_event(String.trim_trailing(line, "\n"))
        projected
      end)

    assert Enum.any?(events, &match?(%ThinkingEvent{content: "Need tool"}, &1))
    assert Enum.any?(events, &match?(%ToolUseEvent{tool_name: "shell"}, &1))
    assert Enum.any?(events, &match?(%ToolResultEvent{tool_call_id: "tool-grok-1"}, &1))
  end

  test "parse_event/1 lifts structured_output onto ResultEvent.object" do
    line =
      Jason.encode!(%{
        "type" => "result",
        "subtype" => "success",
        "is_error" => false,
        "result" => "{\"answer\":\"Paris\"}",
        "structured_output" => %{"answer" => "Paris"}
      })

    assert {:ok, [%ResultEvent{object: %{"answer" => "Paris"}}]} = Types.parse_event(line)
  end
end
