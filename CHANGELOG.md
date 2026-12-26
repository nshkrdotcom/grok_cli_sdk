# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.5.0] - 2026-12-25

### Changed

- Keep prompts beginning with a dash separate from CLI options.
- Stream the live example directly to stdout and verify the assembled text
  against the completed result without printing the answer again.
- Rename the Hex package to `grok_cli_sdk`, the OTP app to
  `:grok_cli_sdk`, the Elixir modules to `GrokCliSdk.*`, and the GitHub
  repository to `nshkrdotcom/grok_cli_sdk`. The provider slot is `:grok`.
- Retarget the SDK to the Grok CLI. Default command is `grok`, bypass
  permission emits `--always-approve`, and argv uses native Grok flags.
- Parse `grok models` output, map `status` to `grok whoami`, and map session
  listing to `grok sessions list`.
- Stop invoking `create-chat`; Grok treats that token as a prompt.
- Materialize `Options.api_key` as `XAI_API_KEY`. The installed CLI also
  accepts legacy `GROK_CODE_XAI_API_KEY` when `XAI_API_KEY` is unset.
  Current public docs brand the platform SpaceXSI; the credential name
  stayed `XAI_API_KEY`.
- Require `cli_subprocess_core ~> 0.12.0`.
- Use a sibling Core checkout for local Mix when that checkout is present.
  Hex packaging still declares the Hex requirement.
- Accept `:reasoning_effort` and emit Grok `--reasoning-effort` from the
  resolved model payload.
- State the Grok CLI, default model `grok-4.7`, and reasoning-effort support
  at the top of the README.
- Make `examples/simple_stream.exs` print live assistant deltas, and default
  the example suite to `grok-4.7` with `--reasoning-effort low`.
- Print each `simple_stream.exs` assistant delta with elapsed milliseconds so
  a live run shows the stream instead of one final burst.
- Accept `:output_schema`, `:max_turns`, `:tools`, `:disallowed_tools`,
  `:allow`, and `:deny`, emit the matching Grok flags, and project
  `structured_output` onto `ResultEvent.object`.
- Add live examples for structured output, headless tool controls, and
  session resume.
- Treat native `--json-schema` as blocked on Grok Build 2.0 unified login.
  The structured-output example reports that block and exits 20 so
  `run_all.sh` skips it.
- Drop the leftover 0.3 migration guide and refresh the guides for
  `grok_cli_sdk` 0.5.0, including ASM `~> 0.5.0`, live examples, streaming
  proof, and the blocked `--json-schema` path.
- Fold the unpublished 0.4.2 dependency refresh onto Core 0.11.0 into this
  release, then move the Core requirement forward to 0.12.0.
- Refresh the lockfile, including `earmark_parser` 1.4.49.

## [0.4.1] - 2026-09-29

### Changed

- Update all dependency requirements and regenerate lockfiles against current published releases, including `cli_subprocess_core ~> 0.9.3`.


## [0.4.0] - 2026-09-17

### Changed

- Require `cli_subprocess_core ~> 0.8.0` for compatibility with the current SDK and Agent Session Manager release train.

## [0.3.0] - 2026-08-11

### Changed

- Updated the runtime boundary to `cli_subprocess_core ~> 0.7.0`, making the
  SDK compatible with the current Agent Session Manager dependency graph.
- Release checks now prove that repository-only `build_support` tooling is
  excluded from the published package.

## [0.2.0] - 2026-07-27

### Changed

- Adopted the shared dependency-source contract, including deterministic
  source selection, source-lock verification, release DAG ordering, and a
  fail-closed preflight for the exact local sibling release on Hex. Nested
  package tasks resolve the helper-owning repository, and manifest self-entries
  are excluded from prerequisites.
- Release metadata now targets `cli_subprocess_core ~> 0.3.0`.

## [0.1.0] - 2026-07-13

### Added

- Grok Agent CLI option validation and provider-native argv rendering for
  model, workspace, mode, permissions, sandbox, MCP approval, worktrees,
  plugins, headers, resume, and continuation.
- Lazy streaming and synchronous prompt APIs backed by the shared Grok
  profile and `CliSubprocessCore` command/session facades.
- Typed init, assistant, thinking, tool-use, tool-result, result, and error
  event projection with fixture coverage for partial output and tool calls.
- Governed authority launch support that fails closed on caller command, cwd,
  environment, API key, model environment, and execution-surface smuggling.
- Grok command, MCP, model-list, and session helpers, including pure parsers
  for model and session output.
- SDK-direct examples, offline fixtures, a live opt-in gate, and a provider
  behavior manifest covering the documented Grok CLI contract.
- Full README onboarding and HexDocs guides for options, authentication,
  configuration, streaming, synchronous runs, sessions, errors, architecture,
  governed launch, MCP, testing, and ASM integration.

### Changed

- Restricted the Hex archive to consumer-facing source, guides, examples, and
  public documentation/assets, with a consistent 200px README presentation.
- Prepared the first Hex release for Elixir `~> 1.19` and
  `cli_subprocess_core ~> 0.2.0`.

### Security

- Runtime library code accepts explicitly materialized credentials and does
  not read the host OS environment directly.
- API keys are placed only in the child environment, never on argv, and
  governed launch rejects unmanaged credential or placement overrides.

[0.5.0]: https://github.com/nshkrdotcom/grok_cli_sdk/compare/v0.4.1...v0.5.0
[0.4.1]: https://github.com/nshkrdotcom/grok_cli_sdk/compare/v0.4.0...v0.4.1
[0.4.0]: https://github.com/nshkrdotcom/grok_cli_sdk/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/nshkrdotcom/grok_cli_sdk/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/nshkrdotcom/grok_cli_sdk/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/nshkrdotcom/grok_cli_sdk/releases/tag/v0.1.0
