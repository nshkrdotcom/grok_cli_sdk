# Models

`GrokCliSdk.Models` wraps `grok models` and parses the output into model
entries.

```elixir
{:ok, models} = GrokCliSdk.Models.list()

Enum.map(models, fn model ->
  {model.id, model.label, model.default?}
end)
```

## Default Model

```elixir
{:ok, maybe_default} = GrokCliSdk.Models.default_model()
```

The function returns `{:ok, nil}` when Grok does not mark a default model in
the command output.

On 2026-12-25, `grok models` reported default model `grok-4.7`. The Grok
family entries in that listing were `grok-4.7`, `grok-4.6`, and `grok-4.5`.
The same listing also included other hosted models, including `composer-2.5`.
Live `grok models` output is the authority for the current catalog.

## Reasoning effort

```elixir
GrokCliSdk.Options.new!(model: "grok-4.7", reasoning_effort: :low)
```

Grok 4.7 supports `low`, `medium`, `high`, and `xhigh`. The SDK accepts an
atom or string and uses the Core catalog to validate the choice. A live
model listing and the installed catalog can differ.

## Validate a Model

```elixir
case GrokCliSdk.Models.validate_model("grok-4.7") do
  :ok -> :ok
  {:error, {:unknown_model, model}} -> raise "unknown model: #{model}"
  {:error, error} -> {:error, error}
end
```

Validation is a live CLI check. It should be used in operator tooling, not in
hot paths that need to avoid a subprocess call.

## Parsing

`parse/1` is pure and covered by fixture tests:

```elixir
GrokCliSdk.Models.parse("""
Default model: grok-4.7

Available models:
  - default
  * grok-4.7 (default)
  - grok-4.6
""")
```

Banner lines are skipped. Lines beginning with `*` are treated as default-model
entries. A trailing `(default)` suffix is stripped from the model id.
