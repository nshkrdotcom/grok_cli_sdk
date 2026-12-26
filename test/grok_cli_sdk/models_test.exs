defmodule GrokCliSdk.ModelsTest do
  use ExUnit.Case, async: true

  alias GrokCliSdk.Models

  test "parse/1 reads Grok model list banners and default markers" do
    output = """
    You are logged in with grok.com.

    Default model: grok-4.7

    Available models:
      - default
      * grok-4.7 (default)
      - grok-4.6
    """

    assert [
             %Models.Model{id: "default", default?: false},
             %Models.Model{id: "grok-4.7", default?: true},
             %Models.Model{id: "grok-4.6", default?: false}
           ] = Models.parse(output)
  end
end
