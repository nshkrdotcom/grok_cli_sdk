defmodule GrokCliSdk.LiveTest do
  use ExUnit.Case, async: false

  alias GrokCliSdk.Options
  alias GrokCliSdk.Types.ResultEvent

  @moduletag :live

  test "real Grok CLI streams and returns exact text" do
    events =
      "Reply with exactly: GROK_SDK_LIVE_OK"
      |> GrokCliSdk.execute(%Options{permission_mode: :bypass, timeout_ms: 120_000})
      |> Enum.to_list()

    assert Enum.any?(events, &match?(%ResultEvent{result: "GROK_SDK_LIVE_OK"}, &1))
  end
end
