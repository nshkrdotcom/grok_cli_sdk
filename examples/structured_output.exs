Code.require_file("support/example_helper.exs", __DIR__)

alias GrokCliSdk.Error
alias GrokCliSdk.Examples.Helper
alias GrokCliSdk.Types.{ErrorEvent, ResultEvent}

config = Helper.parse!()
Helper.print_header("structured_output", config)

schema = %{
  "type" => "object",
  "properties" => %{"answer" => %{"type" => "string"}},
  "required" => ["answer"],
  "additionalProperties" => false
}

args = Helper.render_args(config, [output_schema: schema, max_turns: 1], "Schema render")
Helper.assert_arg(args, "--json-schema")

prompt = "What is the capital of France? Put only that city name in answer."
options = Helper.options(config, output_schema: schema, max_turns: 1)

events =
  prompt
  |> GrokCliSdk.execute(options)
  |> Enum.to_list()

result = Enum.find(events, &match?(%ResultEvent{}, &1))
error = Enum.find(events, &match?(%ErrorEvent{}, &1))

cond do
  match?(%ResultEvent{object: %{"answer" => answer}} when is_binary(answer), result) ->
    IO.puts("structured_answer=#{inspect(result.object["answer"])}")

    unless String.contains?(String.downcase(result.object["answer"]), "paris") do
      Mix.raise("expected structured answer Paris, got #{inspect(result.object)}")
    end

  Error.structured_output_blocked?(error) ->
    IO.puts("structured_output=blocked")

    IO.puts(
      "Native --json-schema is blocked on this Grok Build 2.0 unified login. " <>
        "The SDK still emits the flag. Ordinary runs, streaming, tools, and resume are unaffected."
    )

    System.halt(20)

  match?(%ErrorEvent{}, error) ->
    Mix.raise("structured output failed: #{error.message}")

  true ->
    Mix.raise("expected ResultEvent.object.answer from --json-schema, got #{inspect(result)}")
end
