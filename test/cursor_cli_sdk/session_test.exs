defmodule CursorCliSdk.SessionTest do
  use ExUnit.Case, async: true

  alias CursorCliSdk.Session

  test "parse_list_output/1 skips Grok session table headers" do
    output = """
    (no label)
    SESSION ID                            CREATED     UPDATED     SOURCE      SUMMARY
    b25af830-230c-46bf-aca9-b32c75557694  2026-12-26  2026-12-26  agent-host  create-chat
    """

    assert [
             %Session.Entry{
               id: "b25af830-230c-46bf-aca9-b32c75557694",
               label: label
             }
           ] = Session.parse_list_output(output)

    assert label =~ "create-chat"
  end

  test "parse_list_output/1 returns session entries" do
    assert [
             %Session.Entry{id: "abc123", label: "First session"},
             %Session.Entry{id: "def456", label: "Second"}
           ] = Session.parse_list_output("abc123 First session\ndef456\tSecond\n")
  end
end
