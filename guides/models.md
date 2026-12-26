# Models

`CursorCliSdk.Models` wraps `grok models` and parses the output into model
entries.

```elixir
{:ok, models} = CursorCliSdk.Models.list()

Enum.map(models, fn model ->
  {model.id, model.label, model.default?}
end)
```

## Default Model

```elixir
{:ok, maybe_default} = CursorCliSdk.Models.default_model()
```

The function returns `{:ok, nil}` when Grok does not mark a default model in
the command output.

On 2026-12-25, `grok models` reported default model `grok-4.7`. The Grok
family entries in that listing were `grok-4.7`, `grok-4.6`, and `grok-4.5`.
The same listing also included other hosted models, including `composer-2.5`.
Live `grok models` output is the authority for the current catalog.

## Validate a Model

```elixir
case CursorCliSdk.Models.validate_model("grok-4.7") do
  :ok -> :ok
  {:error, {:unknown_model, model}} -> raise "unknown model: #{model}"
end
```

Validation is a live CLI check. It should be used in operator tooling, not in
hot paths that need to avoid a subprocess call.

## Parsing

`parse/1` is pure and covered by fixture tests:

```elixir
CursorCliSdk.Models.parse("""
Default model: grok-4.7

Available models:
  - default
  * grok-4.7 (default)
  - grok-4.6
""")
```

Banner lines are skipped. Lines beginning with `*` are treated as default-model
entries. A trailing `(default)` suffix is stripped from the model id.
