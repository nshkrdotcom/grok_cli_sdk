# Sessions

`GrokCliSdk.Session` wraps Grok session listing and continuation helpers.

## List Sessions

```elixir
{:ok, sessions} = GrokCliSdk.Session.list_sessions()
```

Each entry is a `%GrokCliSdk.Session.Entry{}` with:

- `id`
- `label`
- `updated_at`
- `raw_line`

The parser accepts whitespace- and tab-separated CLI output.

## Resume a Session

```elixir
events =
  GrokCliSdk.Session.resume_session(
    "session-id",
    GrokCliSdk.Options.new!(permission_mode: :bypass),
    "Continue with a short summary."
  )

Enum.to_list(events)
```

This sets `Options.resume` and streams through the normal runtime path.

## Continue Latest

```elixir
GrokCliSdk.Session.continue_latest(
  GrokCliSdk.Options.new!(permission_mode: :bypass),
  "Continue the latest conversation."
)
|> Enum.to_list()
```

This sets `Options.continue` for runtimes that expose latest-session
continuation.
