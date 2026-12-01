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

Closure fields: `authorizationStatus`, `events`, `register`, `unregister`, `openAppSettings`, `finishOpenedAppFromNotificationResponse`, `deliverOpenedAppFromNotification`, `registerOpenedNotificationResponseCompletion` (**T-690** / **T-695**; host-only **T-717**).

Host wiring (**T-717**, closed **P-004**): ``live`` does **not** assign `UNUserNotificationCenter.current().delegate`. The app installs ``UNUserNotificationCenterDelegate`` using [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md) and ``PushNotificationCenterRouting``.

### Notification open payload (ADR 0012 **T-555**)

`events` → `.openedAppFromNotification(snapshot:)` carries ``PushNotificationResponseSnapshot``. Host delegates call ``deliverOpenedAppFromNotification(snapshot:)``. Register UIKit `didReceive` completion via ``registerOpenedNotificationResponseCompletion``; call ``finishOpenedAppFromNotificationResponse()`` after handling the event. Enforced in `audit_unchecked_sendable_ci_holds.sh`.

## Live implementation (T-276 / **T-717**)

| Type | Role |
| --- | --- |
| `LivePushNotificationsClient` | `Sendable` engine — auth, stream, foreground observer, registration, host completion slot |
| `PushNotificationCenterRouting` | Sendable routing SSOT (**P-004** / **T-673**) — `PushNotificationCenterRouting.swift` |

Wiring: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) (async direct capture, **E-012** — no `LockIsolated` holder).

## `@unchecked` site

**Resolved T-717:** package `LivePushNotificationsCenterDelegate` removed; push has **0** dependency `@unchecked` sites. Budget **1+5+1** (**T-439**).

## Enforcement

- `audit_dependency_unchecked_sendable_sites.sh` — push not listed (**T-422** / **T-717**).
- `audit_unchecked_sendable_ci_holds.sh` — `LivePushNotificationsClient: Sendable`; `PushNotificationResponseSnapshot`; forbid package `center.delegate` assignment (**T-717**).
- `audit_dependency_client_shapes.sh` — this doc + struct client (**T-717** host routing).
- `audit_dependency_layout.sh` — forbids `PushNotificationsClient+LiveDelegate.swift` (**T-717**).
- `audit_product_gates.sh` — Example host delegate + `PushNotificationCenterRouting` (**T-715**).

## Product gate (P-004)

**Resolved T-717** — package delegate deleted; Example hosts ``ExampleNotificationCenterDelegate``. ADR: [adr/0013-host-notification-center-delegate.md](./adr/0013-host-notification-center-delegate.md). Host SSOT: [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md).

## Related

- `AGENTS.md` (agent entry point)
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)
- [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (`pushNotifications`)
- [adr/0012-sendable-event-payloads.md](./adr/0012-sendable-event-payloads.md)
- [adr/0013-host-notification-center-delegate.md](./adr/0013-host-notification-center-delegate.md) (**P-004**)