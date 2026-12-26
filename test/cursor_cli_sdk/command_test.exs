defmodule CursorCliSdk.CommandTest do
  use ExUnit.Case, async: true

  alias CursorCliSdk.{Command, Error}

  test "command helpers build Grok argv" do
    capture = Path.join(CursorCliSdk.TestSupport.tmp_dir!("cursor-command"), "argv")

    script =
      CursorCliSdk.TestSupport.executable_script!("""
      printf '%s\\n' "$@" > "#{capture}"
      printf 'ok\\n'
      """)

    assert {:ok, "ok"} = Command.models(cli_command: script)
    assert File.read!(capture) == "models\n"

    assert {:ok, "ok"} = Command.version(cli_command: script)
    assert File.read!(capture) == "--version\n"

    assert {:ok, "ok"} = Command.status(cli_command: script)
    assert File.read!(capture) == "whoami\n"

    assert {:ok, "ok"} = Command.list_sessions(cli_command: script)
    assert File.read!(capture) == "sessions\nlist\n"

    assert {:error, %Error{kind: :config_invalid, message: message}} = Command.create_chat()
    assert message =~ "no create-chat command"
  end
end
