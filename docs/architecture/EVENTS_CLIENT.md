# `EventsClient` template (SSOT)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Canonical pub/sub dependency shape for **event enums** in Xcore and host apps.

## Package scope

| Item | Location |
| --- | --- |
| Generic client | `Sources/Xcore/Swift/Dependencies/EventsClient.swift` (`#if canImport(Combine)`) |
| Sole production typealias | `AppPhaseClient` = `EventsClient<AppPhase>` → `appPhase` key |
| Tests | `EventsClientTests` (generic `.live` hub); `AppPhaseClientTests` for `appPhase` ([DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md)) |

Host apps define additional keys by extending `DependencyValues` (pattern in `EventsClient.swift` doc comment). The Xcore package registers **one** concrete `EventsClient` key: `appPhase`.

## Variants

| Variant | `send` | `receive` |
| --- | --- | --- |
| `.live` | `PassthroughSubject` | shared erased publisher |
| `.noop` | no-op | `.none` |
| `.unimplemented` | `reportIssue` | `Empty` + issue |

## When to use

- Many senders, many subscribers, **no** shared service state → prefer `EventsClient<Event>` over ad hoc `NotificationCenter` or one-off publishers.
- UIKit / lifecycle payloads → see [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) for **P-003** test defaults and ADR **0012** `Sendable` snapshots on `AppPhase` (**T-550**).

## When not to use

- Platform I/O, analytics SDK, or session orchestration → use a closure struct client ([ADR 0002](./adr/0002-dependency-client-template.md)).
- Shared persistence → `Pond` or app-specific storage.

## Enforcement

- `audit_dependency_client_shapes.sh` — exactly **one** in-package `EventsClient` typealias (`AppPhaseClient`); zero protocol clients.
- `audit_dependency_client_tests.sh` — `appPhase` test path listed in `DEPENDENCY_CLIENT_TESTS.md`.

## Related

- [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) — § Composite registration (components, not DI keys); Patterns
- [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) · [COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md) — ADR 0004 dedupe lists (**T-349–T-354**); event bus is out of scope
- [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md) — Event client row
- [adr/0004-composite-registration.md](./adr/0004-composite-registration.md) — complements struct clients, not events