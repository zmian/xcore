# Push notifications client

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Canonical shape and live engine layout for `PushNotificationsClient` (struct client per ADR 0002).

## Public API

| Item | Value |
| --- | --- |
| Type | `struct PushNotificationsClient: Sendable` |
| Dependency key | `pushNotifications` |
| Location | `Swift/Dependencies/PushNotificationsClient/` |
| Variants | `.live`, `.noop`, `.unimplemented` (folder split) |
| Platform | `#if canImport(UserNotifications)` |

Closure fields: `authorizationStatus`, `events`, `register`, `unregister`, `openAppSettings`, `finishOpenedAppFromNotificationResponse`, `deliverOpenedAppFromNotification`, `registerOpenedNotificationResponseCompletion` (**T-690** / **T-695**; **P-004** host path).

Live configuration (**T-700**): ``LiveConfiguration/packageDelegate`` (default ``live``) vs ``LiveConfiguration/hostDelegate`` via ``live(configuration:)``.

### Notification open payload (ADR 0012 **T-555**)

`events` → `.openedAppFromNotification(snapshot:)` carries ``PushNotificationResponseSnapshot`` (identifiers + `userInfoJSON`). Live center delegate and host delegates (after **P-004**) use ``deliverOpenedAppFromNotification(snapshot:)`` to emit the event. The UIKit `withCompletionHandler` closure is stored on ``LivePushNotificationsCenterDelegate`` (`pendingDidReceiveCompletion`); call ``finishOpenedAppFromNotificationResponse()`` after handling the event (live client only). Enforced in `audit_unchecked_sendable_ci_holds.sh`.

## Live implementation (T-276)

| Type | Role |
| --- | --- |
| `LivePushNotificationsClient` | `Sendable` engine — auth, stream, foreground observer, registration |
| `LivePushNotificationsCenterDelegate` | `@unchecked` `NSObject` + `UNUserNotificationCenterDelegate` — forwards via `PushNotificationCenterRouting` (**T-673**); holds pending `didReceive` completion |
| `PushNotificationCenterRouting` | Sendable routing SSOT (**P-004** / **T-673**) — `PushNotificationCenterRouting.swift` |

Wiring: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) (async direct capture, **E-012** — no `LockIsolated` holder).

## `@unchecked` site (**T-422**)

| Symbol | File | Inventory |
| --- | --- | --- |
| `LivePushNotificationsCenterDelegate` | `PushNotificationsClient+LiveDelegate.swift` | [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) § Site inventory |

Budgeted by `audit_dependency_unchecked_sendable_sites.sh` (**2** dependency `@unchecked` sites — delegates only; **T-627**).

## Enforcement

- `audit_dependency_unchecked_sendable_sites.sh` — `LivePushNotificationsCenterDelegate` listed (**T-422**).
- `audit_unchecked_sendable_ci_holds.sh` — `LivePushNotificationsClient: Sendable`; `LivePushNotificationsCenterDelegate`; `PushNotificationResponseSnapshot`; forbid `NSObject` on engine (T-276, T-285).
- `audit_dependency_client_shapes.sh` — this doc + struct client (engine/delegate: `ci_holds`).
- `audit_dependency_layout.sh` — `+Live` in `PushNotificationsClient+Live.swift`; delegate in `PushNotificationsClient+LiveDelegate.swift` (**T-598**).

## Product gate (P-004)

Host ownership of `UNUserNotificationCenter.delegate` is required before deleting `LivePushNotificationsCenterDelegate` (**8→7**). Proposed migration: [adr/0013-host-notification-center-delegate.md](./adr/0013-host-notification-center-delegate.md); ranked lever: [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1**.

Host integration SSOT: [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md) (**T-685**). Routing types in `PushNotificationCenterRouting.swift` — map `UNNotificationResponse` / `UNNotification` (or `foregroundAppPhase(userInfo:)`) to ``PushNotificationResponseSnapshot`` and ``AppPhase`` (**T-673** / **T-682**).

Closure requires product confirmation that:

1. Example (and downstream apps) can own a single center delegate that forwards into `PushNotificationsClient` + `AppPhase` without the package assigning `center.delegate` in `LivePushNotificationsClient.init()`.
2. `finishOpenedAppFromNotificationResponse()` semantics and ADR **0012** snapshots stay stable.
3. `PushNotificationsClient+LiveDelegate.swift` is deleted and dependency `@unchecked` inventory drops to **1** site.

## Sendable coupling (P-004)

While **P-004** is open, `LivePushNotificationsCenterDelegate` remains in the **2** dependency `@unchecked` budget (**T-422**). Index: [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-672**); [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md); [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md).

## Enforcement (P-004)

`audit_product_gates.sh` — **P-004** row links this doc; enforces Example `hostDelegate` + `PushNotificationCenterRouting` (**T-715** / **T-713**). Until closure: `audit_dependency_unchecked_sendable_sites.sh`, `audit_unchecked_sendable_ci_holds.sh`, `audit_dependency_layout.sh` (delegate file required).

## Related

- `AGENTS.md` (agent entry point)
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)
- [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (`pushNotifications`)
- [adr/0012-sendable-event-payloads.md](./adr/0012-sendable-event-payloads.md)
- [adr/0013-host-notification-center-delegate.md](./adr/0013-host-notification-center-delegate.md) (**P-004**)