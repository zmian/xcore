# ADR 0013: Host-owned `UNUserNotificationCenter` delegate

## Status

Accepted (**T-717**) — proposed **T-672**, implemented product gate **P-004** ([PUSH_NOTIFICATIONS_CLIENT.md](../PUSH_NOTIFICATIONS_CLIENT.md)).

## Context

Until **T-717**, `PushNotificationsClient.live` installed `LivePushNotificationsCenterDelegate` as `UNUserNotificationCenter.current().delegate` inside `LivePushNotificationsClient` ([`PushNotificationsClient+Live.swift`](../../../Sources/Xcore/Swift/Dependencies/PushNotificationsClient/PushNotificationsClient+Live.swift)). That delegate was the only reason for a dependency `@unchecked Sendable` site in push notifications (**T-422**).

Problems (addressed by this ADR):

1. **Ownership** — only one center delegate; package assignment prevented the host from composing with its own `UNUserNotificationCenterDelegate` chain.
2. **Sendable budget** — `LivePushNotificationsCenterDelegate` was an `NSObject` bridge; rank **1** lever in [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](../DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) targeted deleting this type (**8→7**).
3. **Precedent** — lifecycle integration already documents host wiring in-package via `PhaseForwarderAppDelegate` ([APP_PHASE_CLIENT.md](../APP_PHASE_CLIENT.md)); push could mirror that pattern without making push fully host-wired like `AppMonitoring`.

ADR **0010** accepted in-package `+LiveDelegate.swift` until a reduction landed; this ADR describes that reduction (implemented **T-717**).

## Decision (implemented **T-717**)

1. **Host-only package live** — `PushNotificationsClient.live` does not set `UNUserNotificationCenter.current().delegate`; host owns the center delegate.
2. **Host SSOT** — [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](../PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md) (**T-685**); Example `ExampleNotificationCenterDelegate` forwards via `PushNotificationCenterRouting` (**T-673**).
3. **Deleted package delegate** — `PushNotificationsClient+LiveDelegate.swift` removed; dependency `@unchecked` **1** site; budget **8→7**.
4. **Enforcement** — `audit_dependency_layout.sh`, `audit_dependency_unchecked_sendable_sites.sh`, `audit_unchecked_sendable_ci_holds.sh`, `audit_product_gates.sh` (Example routing).

## Consequences

- **Breaking** — apps depending on implicit delegate installation must add host forwarding (documented in Example).
- **Non-goals** — does not change ADR **0012** snapshot payloads or ADR **0010** MapKit delegate (**P-005** rank **1** / **E-014** remain separate).
- **Closed T-717** — `LivePushNotificationsCenterDelegate` removed; do not add `@MainActor` on remaining platform delegate classes (**E-014**).

## Related

- [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](../DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) — rank **1** done; address rank **1** (**P-005**) remains
- [PUSH_NOTIFICATIONS_CLIENT.md](../PUSH_NOTIFICATIONS_CLIENT.md) § Product gate (**P-004**)
- [PRODUCT_GATES.md](../PRODUCT_GATES.md)
- [adr/0010-platform-live-delegates.md](./0010-platform-live-delegates.md)