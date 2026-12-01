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

Closure fields: `authorizationStatus`, `events`, `register`, `unregister`, `openAppSettings`, `finishOpenedAppFromNotificationResponse`.

### Notification open payload (ADR 0012 **T-555**)

`events` → `.openedAppFromNotification(snapshot:)` carries ``PushNotificationResponseSnapshot`` (identifiers + `userInfoJSON`). The UIKit `withCompletionHandler` closure is stored on ``LivePushNotificationsCenterDelegate`` (`pendingDidReceiveCompletion`); call ``finishOpenedAppFromNotificationResponse()`` after handling the event (live client only). Enforced in `audit_unchecked_sendable_ci_holds.sh`.

## Live implementation (T-276)

| Type | Role |
| --- | --- |
| `LivePushNotificationsClient` | `Sendable` engine — auth, stream, foreground observer, registration |
| `LivePushNotificationsCenterDelegate` | `@unchecked` `NSObject` + `UNUserNotificationCenterDelegate` — forwards tap/foreground payloads; holds pending `didReceive` completion |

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

## Related

- `AGENTS.md` (agent entry point)
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)
- [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (`pushNotifications`)
- [adr/0012-sendable-event-payloads.md](./adr/0012-sendable-event-payloads.md)