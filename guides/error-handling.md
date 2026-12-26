# Error Handling

SDK operations return `%GrokCliSdk.Error{}` for normalized failures.

```elixir
case GrokCliSdk.run("Hello") do
  {:ok, text} ->
    text

  {:error, %GrokCliSdk.Error{kind: :auth_error} = error} ->
    raise error.message

  {:error, %GrokCliSdk.Error{} = error} ->
    {:error, error}
end
```

## Error Fields

| Field | Meaning |
| --- | --- |
| `:kind` | Stable normalized error atom |
| `:message` | Human-readable summary |
| `:cause` | Original exception or runtime failure |
| `:details` | Stderr or additional diagnostic text |
| `:context` | Map of command/runtime context |
| `:exit_code` | CLI exit code when known |

## Common Kinds

- `:auth_error`
- `:cli_not_found`
- `:config_error` (CLI exit 52)
- `:config_invalid` (invalid settings)
- `:no_result` (no final text or assistant deltas)
- `:input_error`
- `:parse_error`
- `:stream_start_failed`
- `:stream_timeout`
- `:transport_error`
- `:transport_exit`
- `:user_cancelled`

## Structured output availability

`GrokCliSdk.Error.structured_output_blocked?/1` is true when the CLI refuses
native `--json-schema` on a Grok Build 2.0 unified login that uses
Cursor-managed inference. The SDK still emits the flag. Ordinary runs do not
need it.

## Stream Errors

`execute/2` emits `%GrokCliSdk.Types.ErrorEvent{}` instead of raising.
Fatal stream errors stop the enumerable.

## Command Errors

Command helpers such as `GrokCliSdk.Command.models/1` and
`GrokCliSdk.MCP.list/1` return `{:error, %GrokCliSdk.Error{}}` when the CLI
exits non-zero or cannot be launched.
