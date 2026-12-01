# ADR 0013: Host-owned `UNUserNotificationCenter` delegate

## Status

Accepted (**T-717**) — proposed **T-672**, implemented product gate **P-004** ([PUSH_NOTIFICATIONS_CLIENT.md](../PUSH_NOTIFICATIONS_CLIENT.md)).

## Context

`PushNotificationsClient.live` installs `LivePushNotificationsCenterDelegate` as `UNUserNotificationCenter.current().delegate` inside `LivePushNotificationsClient` ([`PushNotificationsClient+Live.swift`](../../../Sources/Xcore/Swift/Dependencies/PushNotificationsClient/PushNotificationsClient+Live.swift)). That delegate is the only reason for a dependency `@unchecked Sendable` site in push notifications (**T-422**).

Problems:

1. **Ownership** — only one center delegate; package assignment prevents the host from composing with its own `UNUserNotificationCenterDelegate` chain.
2. **Sendable budget** — `LivePushNotificationsCenterDelegate` is an `NSObject` bridge; rank **1** lever in [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](../DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) targets deleting this type (**8→7**).
3. **Precedent** — lifecycle integration already documents host wiring in-package via `PhaseForwarderAppDelegate` ([APP_PHASE_CLIENT.md](../APP_PHASE_CLIENT.md)); push can mirror that pattern without making push fully host-wired like `AppMonitoring`.

ADR **0010** accepts in-package `+LiveDelegate.swift` until a reduction lands; this ADR describes that reduction.

## Decision (on **P-004** closure)

1. **Stop implicit delegate capture** — **T-700:** ``live(configuration: .hostDelegate)`` skips `center.delegate` assignment; default ``.live`` keeps package-owned wiring until Example migrates, then switches to host configuration and deletes the package delegate.
2. **Host SSOT** — [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](../PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md) (**T-685**); Example (or app target) owns a single `UNUserNotificationCenterDelegate` that forwards via `PushNotificationCenterRouting` (**T-673**):
   - `userNotificationCenter(_:didReceive:withCompletionHandler:)` → ``registerOpenedNotificationResponseCompletion`` (**T-695**) + ``deliverOpenedAppFromNotification`` (**T-690**) + ``finishOpenedAppFromNotificationResponse``.
   - `userNotificationCenter(_:willPresent:withCompletionHandler:)` → `PushNotificationCenterRouting.foregroundAppPhase(userInfo:)` / `foregroundAppPhase(for:)` (**T-682**).
3. **Delete package delegate** — remove `PushNotificationsClient+LiveDelegate.swift` and `LivePushNotificationsCenterDelegate`; update [DEPENDENCY_UNCHECKED_SENDABLE.md](../DEPENDENCY_UNCHECKED_SENDABLE.md) site inventory (**2→1** dependency sites; package budget **8→7**).
4. **Enforcement** — extend `audit_dependency_unchecked_sendable_sites.sh`, `audit_dependency_layout.sh` (delegate file removal), and `audit_unchecked_sendable_ci_holds.sh` after macOS CI proof; forbids reintroducing in-package `UNUserNotificationCenterDelegate` without ADR amendment.

## Consequences

- **Breaking** — apps depending on implicit delegate installation must add host forwarding (documented in Example).
- **Non-goals** — does not change ADR **0012** snapshot payloads or ADR **0010** MapKit delegate (rank **2** / **E-014** remain separate).
- **Closed T-717** — `LivePushNotificationsCenterDelegate` removed; do not add `@MainActor` on remaining platform delegate classes (**E-014**).

## Related

- [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](../DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1**
- [PUSH_NOTIFICATIONS_CLIENT.md](../PUSH_NOTIFICATIONS_CLIENT.md) § Product gate (**P-004**)
- [PRODUCT_GATES.md](../PRODUCT_GATES.md)
- [adr/0010-platform-live-delegates.md](./0010-platform-live-delegates.md)