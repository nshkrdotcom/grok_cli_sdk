# Architecture

`grok_cli_sdk` is a provider-native Elixir SDK above the normalized subprocess
stack. It does not implement its own erlexec transport.

```mermaid
flowchart TD
  App[Application code] --> SDK[GrokCliSdk]
  SDK --> CoreProfile[CliSubprocessCore.ProviderProfiles.Grok]
  SDK --> CoreSession[CliSubprocessCore.Session]
  CoreSession --> ExecutionPlane[execution_plane subprocess transport]
  CoreProfile --> Events[Typed GrokCliSdk events]
  SDK --> ASM[agent_session_manager SDK lane]
```

## Layers

| Layer | Responsibility |
| --- | --- |
| `GrokCliSdk.Options` | Typed caller input and validation |
| `GrokCliSdk.ArgBuilder` | Grok argv rendering |
| `GrokCliSdk.CLI` | Command resolution and invocation construction |
| `GrokCliSdk.Runtime.CLI` | Session-shaped runtime used by ASM and streams |
| `GrokCliSdk.Stream` | Lazy enumerable over runtime events |
| `GrokCliSdk.Types` | Projection from core events into SDK event structs |
| `CliSubprocessCore.ProviderProfiles.Grok` | Canonical Grok NDJSON parser and core invocation profile |
| `execution_plane` | Process execution transport |

## Boundary Rule

The SDK is provider-native, but it still shares the normalized parser and
subprocess kernel with other CLI providers. Grok-specific flags live in
`Options` and `ArgBuilder`; command execution and event transport stay in
`cli_subprocess_core` / `execution_plane`.

## ASM

ASM uses `GrokCliSdk.Runtime.CLI` on its `:sdk` lane. The `:core` lane remains
available through `CliSubprocessCore.ProviderProfiles.Grok`.
