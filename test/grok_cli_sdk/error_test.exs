defmodule GrokCliSdk.ErrorTest do
  use ExUnit.Case, async: true

  alias GrokCliSdk.Error
  alias GrokCliSdk.Types.ErrorEvent

  @blocked_text "outputSchema (--json-schema) does not apply to Cursor-managed inference, which cannot hold a reply to a JSON Schema"

  test "structured_output_blocked?/1 matches the CLI schema rejection" do
    assert Error.structured_output_blocked?(@blocked_text)

    assert Error.structured_output_blocked?(
             Error.new(kind: :execution_failed, message: @blocked_text)
           )

    assert Error.structured_output_blocked?(%ErrorEvent{
             message: "CLI exited",
             stderr: @blocked_text
           })

    refute Error.structured_output_blocked?("plain grok run failed")
    refute Error.structured_output_blocked?(nil)
  end
end
