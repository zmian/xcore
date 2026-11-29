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

Closure fields: `authorizationStatus`, `events`, `register`, `unregister`, `openAppSettings`.

### `NotificationReceivedHandler` (`@unchecked`)

Public struct on `events` → `.openedAppFromNotification(handler:)`. Holds `UNNotificationCenter`, `UNNotificationResponse`, and the system completion closure — not safely `Sendable` without a **breaking** public API (opaque notification identifiers + `@Sendable` completion only). Enforced in `audit_unchecked_sendable_ci_holds.sh` (T-290). Reduction: redesign event payload, then macOS CI proof (see [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)).

## Live implementation (T-276)

| Type | Role |
| --- | --- |
| `LivePushNotificationsClient` | `Sendable` engine — auth, stream, foreground observer, registration |
| `LivePushNotificationsCenterDelegate` | `@unchecked` `NSObject` + `UNUserNotificationCenterDelegate` — forwards tap/foreground payloads |

Wiring: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) (async direct capture, **E-012** — no `LockIsolated` holder).

## Enforcement

- `audit_unchecked_sendable_ci_holds.sh` — `LivePushNotificationsClient: Sendable`; `LivePushNotificationsCenterDelegate`; forbid `NSObject` on engine (T-276, T-285).
- `audit_dependency_client_shapes.sh` — this doc + struct client (engine/delegate: `ci_holds`).
- `audit_dependency_layout.sh` — `+Live` in `PushNotificationsClient+Live.swift`.

## Related

- `AGENTS.md` (agent entry point)
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)
- [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (`pushNotifications`)