# Testing

The repo uses unit tests, fixture projection tests, live CLI tests, Credo, and
Dialyzer.

## Local QC

```bash
mix format --check-formatted
mix compile --warnings-as-errors
mix test
mix credo --strict
mix dialyzer
mix docs --warnings-as-errors
```

The `mix ci` alias runs the checks through Dialyzer. Run the docs check separately.

## Live Tests

Run the following from the repository root with an authenticated Grok CLI.
Live requests use your account. The structured output example exits with
code 20 when the CLI rejects native schemas on Cursor-managed inference.
The example runner reports that case as a skip.

```bash
mix test.live
mix run examples/simple_stream.exs
mix run examples/grok_4_7_low.exs
mix run examples/headless_tools.exs
mix run examples/session_resume_continue.exs
mix run examples/structured_output.exs
mix run examples/promotion_path/sdk_direct_grok.exs
bash examples/run_all.sh
```

## Fixtures

Fixtures under `test/support/fixtures/` cover:

- simple assistant response
- tool use / tool result response

Projection tests parse these through the same core Grok profile used by live
streams.

## Audits

The SDK follows these input and configuration rules.

- no dynamic atom creation from CLI or JSON input
- no `System.get_env/1` in `lib/**`
- no `--prompt` flag in invocation docs or tests
- no `:workspace` option on `GrokCliSdk.Options`
