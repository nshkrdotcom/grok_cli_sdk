# Architecture

`grok_cli_sdk` is a provider-native Elixir SDK above the normalized subprocess
stack. It does not implement its own erlexec transport.

```mermaid
flowchart TD
  App[Application code] --> SDK[GrokCliSdk]
  App --> ASM[Agent Session Manager]
  ASM -->|SDK lane| SDK
  ASM -->|Core lane| CoreProfile
  SDK --> CoreProfile[CliSubprocessCore.ProviderProfiles.Grok]
  SDK --> CoreSession[CliSubprocessCore.Session]
  CoreSession --> ExecutionPlane[execution_plane_process]
  CoreProfile --> Events[Typed GrokCliSdk events]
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
| `execution_plane_process` | Process execution transport built on `execution_plane` |

## Boundary Rule

The SDK is provider-native, but it still shares the normalized parser and
subprocess kernel with other CLI providers. Grok-specific flags live in
`Options` and `ArgBuilder`. Core and Execution Plane manage subprocesses
and event delivery.

## ASM

ASM uses `GrokCliSdk.Runtime.CLI` on its `:sdk` lane. The `:core` lane remains
available through `CliSubprocessCore.ProviderProfiles.Grok`.
