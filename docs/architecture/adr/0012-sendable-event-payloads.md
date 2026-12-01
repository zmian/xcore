# ADR 0012: Sendable event payloads (`AppPhase`, `NotificationReceivedHandler`)

**Status:** Accepted (**AppPhase** + push open payload implemented **T-550** / **T-555**)  
**Tasks:** **T-544** (module split + ADR); implementation tasks require macOS CI when `@unchecked` count drops  
**Related:** ADR 0007, 0009; [UNCHECKED_SENDABLE_ROADMAP.md](../UNCHECKED_SENDABLE_ROADMAP.md); [PRODUCT_GATES.md](../PRODUCT_GATES.md) (**P-003**)

## Context

ADR 0012 removed two **budget holds** from `audit_unchecked_sendable_ci_holds.sh` (**T-290** / **T-291** legacy IDs). Neither site is an E-001–E-013 CI row:

| Site | Outcome |
| --- | --- |
| `AppPhase` | Plain `Sendable` (**T-550**) — `AppPhaseRemoteNotification*Payload` / registration failure types |
| ~~`NotificationReceivedHandler`~~ | Removed (**T-555**) — `PushNotificationResponseSnapshot` + `finishOpenedAppFromNotificationResponse` |

Annotation deletion and `LockIsolated` wrappers were already ruled out for live clients (E-007, E-012). The remaining lever is **payload API redesign** so `EventsClient` events are plain `Sendable` values.

## Decision

1. **Dependency track complete (**T-546–T-555**):** `AppPhase` and push-open delivery use plain `Sendable` snapshots; do not reintroduce `NotificationReceivedHandler` or `@unchecked` on `AppPhase`. Further `@unchecked` work is outside this ADR — see [UNCHECKED_SENDABLE_ROADMAP.md](../UNCHECKED_SENDABLE_ROADMAP.md).
2. **Prefer** narrow, `Sendable` snapshot structs for cross-actor/event-bus delivery; keep UIKit handles on the forwarding edge (`PhaseForwarderAppDelegate`, push live engine) only.
3. **File layout (T-544):** `AppPhase` enum + dependency registration stay in `AppPhaseClient.swift`; conformances live in `AppPhase+Conformances.swift`. Integration usage SSOT: `PhaseForwarderAppDelegate.swift` (no duplicate multi-step guides on the typealias).

## Payload redesign (dependency track complete)

### `AppPhase`

| Case cluster | Current | Candidate lever |
| --- | --- | --- |
| Scene-aligned | `active`, `inactive`, `background`, … | Already `Sendable` |
| Launch | `launched(launchOptionsJSON:)` | **Done T-548** — ``AppPhaseLaunchOptionsPayload`` |
| Remote notification | `remoteNotificationReceived(userInfoJSON:)` | **Done T-546** — ``AppPhaseRemoteNotificationPayload`` |
| URL | `openURL(_:optionsJSON:)` | **Done T-548** — ``AppPhaseOpenURLOptionsPayload`` |
| Continuity | `continueUserActivity(AppPhaseUserActivitySnapshot)` | **Done T-549** — handler on ``PhaseForwarderAppDelegate/handleContinueUserActivityRestoration`` |

**P-003** still governs `AppPhaseClient` `testValue` / `previewValue` (`.live`); payload redesign is independent.

### `NotificationReceivedHandler` (**T-555** ✓)

| Field | Implementation |
| --- | --- |
| `center`, `response` | ``PushNotificationResponseSnapshot`` on ``Event/openedAppFromNotification(snapshot:)`` |
| `completion` | Host `LockIsolated` via ``registerOpenedNotificationResponseCompletion`` (**T-695**); ``finishOpenedAppFromNotificationResponse()`` — no package delegate (**T-717**) |

## Consequences

- Agents must read this ADR before lowering **`@unchecked` Sendable** via dependency payload changes.
- `audit_dependency_client_shapes.sh` enforces `AppPhase+Conformances.swift` and integration doc SSOT (**T-544**).
- Implementation requires per-key SSOT updates, inventory, `GOVERNANCE_METRICS.md`, and macOS CI evidence.

## Implementation queue

| Slice | Task | Scope | Budget impact |
| --- | --- | --- | --- |
| 1 | **T-546** ✓ | `AppPhase.remoteNotificationReceived(userInfoJSON:)` + ``AppPhaseRemoteNotificationPayload`` | **18** |
| 2 | **T-548** ✓ | `openURL` + `launched` Sendable snapshots | **18** until `continueUserActivity` migrated |
| 3 | **T-549** ✓ | `AppPhaseUserActivitySnapshot`; restoration hook on forwarder | **18** until T-550 |
| 4 | **T-550** ✓ | Plain `Sendable` `AppPhase`; `AppPhaseRemoteNotificationRegistrationFailure` | **17** |
| 5 | **T-555** ✓ | Remove `NotificationReceivedHandler`; `PushNotificationResponseSnapshot` + finish closure | **16** |

## Enforcement

- `audit_registry_catalog.sh` — ADR 0012 listed; `APP_PHASE_CLIENT.md` links ADR 0012 (**T-544**); slice **T-546** row above (**T-545** proof); roadmap cites closed encode track **T-574–T-575** (**T-576**).
- `audit_dependency_client_shapes.sh` — payload JSON encode/decode via ``AppPhasePayloadSnapshotEncoding`` only; `JSONSerialization` confined to that file (**T-574**, **T-575**, **T-576**).
- `audit_unchecked_sendable_ci_holds.sh` — `PushNotificationResponseSnapshot` + plain `AppPhase`; forbid `NotificationReceivedHandler`.