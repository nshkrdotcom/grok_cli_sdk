Code.require_file("support/example_helper.exs", __DIR__)

alias GrokCliSdk.Examples.Helper

config = Helper.parse!()
Helper.print_header("configuration_stagger", config)

IO.puts("spawn_stagger_ms=#{GrokCliSdk.Configuration.spawn_stagger_ms()}")

prompts = [
  {"first", "Reply with exactly: GROK_STAGGER_ONE_OK"},
  {"second", "Reply with exactly: GROK_STAGGER_TWO_OK"}
]

prompts
|> Task.async_stream(
  fn {label, prompt} ->
    {label, GrokCliSdk.run(prompt, Helper.options(config))}
  end,
  max_concurrency: 1,
  timeout: 180_000
)
|> Enum.each(fn
  {:ok, {label, {:ok, text}}} ->
    expected = if label == "first", do: "GROK_STAGGER_ONE_OK", else: "GROK_STAGGER_TWO_OK"

    if text == expected do
      IO.puts("#{label}=#{inspect(text)}")
    else
      Mix.raise("#{label} mismatch: expected #{inspect(expected)}, got #{inspect(text)}")
    end

  {:ok, {label, {:error, error}}} ->
    Mix.raise("#{label} failed: #{Exception.message(error)}")

  {:exit, reason} ->
    Mix.raise("task failed: #{inspect(reason)}")
end)
