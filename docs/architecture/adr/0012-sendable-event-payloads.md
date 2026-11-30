# ADR 0012: Sendable event payloads (`AppPhase`, `NotificationReceivedHandler`)

**Status:** Accepted (**AppPhase** + push open payload implemented **T-550** / **T-555**)  
**Tasks:** **T-544** (module split + ADR); implementation tasks require macOS CI when `@unchecked` count drops  
**Related:** ADR 0007, 0009; [UNCHECKED_SENDABLE_ROADMAP.md](../UNCHECKED_SENDABLE_ROADMAP.md); [PRODUCT_GATES.md](../PRODUCT_GATES.md) (**P-003**)

## Context

Two dependency-layer sites sit on the **budget hold** list (`audit_unchecked_sendable_ci_holds.sh` **T-290**, **T-291**), not in E-001–E-013:

| Site | Why `@unchecked` |
| --- | --- |
| `AppPhase` | UIKit launch options, `[AnyHashable: Any]`, `NSUserActivity`, non-Sendable restoration handlers |
| ~~`NotificationReceivedHandler`~~ | Resolved **T-555** — `PushNotificationResponseSnapshot` + live `finishOpenedAppFromNotificationResponse` |

Annotation deletion and `LockIsolated` wrappers were already ruled out for live clients (E-007, E-012). The remaining lever is **payload API redesign** so `EventsClient` events are plain `Sendable` values.

## Decision

1. **Do not** remove `@unchecked` from these types until associated payload types are replaced or isolated on a **MainActor-only** delivery path with tests proving strict-concurrency `build-test-lint` green.
2. **Prefer** narrow, `Sendable` snapshot structs for cross-actor/event-bus delivery; keep UIKit handles on the forwarding edge (`PhaseForwarderAppDelegate`, push live engine) only.
3. **File layout (T-544):** `AppPhase` enum + dependency registration stay in `AppPhaseClient.swift`; conformances live in `AppPhase+Conformances.swift`. Integration usage SSOT: `PhaseForwarderAppDelegate.swift` (no duplicate multi-step guides on the typealias).

## Payload redesign options (not implemented)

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
| `completion` | `LockIsolated` on ``LivePushNotificationsClient``; ``finishOpenedAppFromNotificationResponse()`` |

## Consequences

- Agents must read this ADR before lowering **`@unchecked` Sendable** via dependency payload changes.
- `audit_dependency_client_shapes.sh` enforces `AppPhase+Conformances.swift` and integration doc SSOT (**T-544**).
- Implementation requires per-key SSOT updates, inventory, `GOVERNANCE_METRICS.md`, and macOS CI evidence.

## Implementation queue

| Slice | Task | Scope | Budget impact |
| --- | --- | --- | --- |
| 1 | **T-546** ✓ | `AppPhase.remoteNotificationReceived(userInfoJSON:)` + ``AppPhaseRemoteNotificationPayload``; remaining UIKit cases keep `@unchecked` | **18** until all payload slices land |
| 2 | **T-548** ✓ | `openURL` + `launched` Sendable snapshots | **18** until `continueUserActivity` migrated |
| 3 | **T-549** ✓ | `AppPhaseUserActivitySnapshot`; restoration hook on forwarder | **18** until T-550 |
| 4 | **T-550** ✓ | Plain `Sendable` `AppPhase`; `AppPhaseRemoteNotificationRegistrationFailure` | **17** |
| 5 | **T-555** ✓ | Remove `NotificationReceivedHandler`; `PushNotificationResponseSnapshot` + finish closure | **16** |

## Enforcement

- `audit_registry_catalog.sh` — ADR 0012 listed; `APP_PHASE_CLIENT.md` links ADR 0012 (**T-544**); slice **T-546** row above (**T-545** proof).
- `audit_unchecked_sendable_ci_holds.sh` — `PushNotificationResponseSnapshot` + plain `AppPhase`; forbid `NotificationReceivedHandler`.