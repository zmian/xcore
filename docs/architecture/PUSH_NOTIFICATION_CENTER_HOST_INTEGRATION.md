# Push notification center host integration (P-004)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for migrating to a host-owned `UNUserNotificationCenter.delegate` per [adr/0013-host-notification-center-delegate.md](./adr/0013-host-notification-center-delegate.md). Product gate **P-004** must close before deleting `PushNotificationsClient+LiveDelegate.swift`.

## Routing SSOT (package)

| API | Use |
| --- | --- |
| `PushNotificationCenterRouting.openedAppSnapshot(from:)` | `didReceive response` → ``PushNotificationResponseSnapshot`` |
| `PushNotificationCenterRouting.foregroundAppPhase(userInfo:)` | `willPresent` → `AppPhase.remoteNotificationReceived` (**T-682**) |
| `PushNotificationCenterRouting.foregroundPresentationOptions` | Pass to `completionHandler` on present |
| ``PushNotificationsClient/finishOpenedAppFromNotificationResponse()`` | After handling `.openedAppFromNotification` |

Live client today still assigns `center.delegate` in `LivePushNotificationsClient.init()` until Example (and downstream apps) adopt the sketch below and **P-004** closes.

## Host delegate sketch (app target)

```swift
import UserNotifications
import Xcore

final class AppNotificationCenterDelegate: NSObject, UNUserNotificationCenterDelegate {
    @Dependency(\.pushNotifications) private var pushNotifications
    @Dependency(\.appPhase) private var appPhase
    private var pendingDidReceiveCompletion: (() -> Void)?

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        pendingDidReceiveCompletion = completionHandler
        let snapshot = PushNotificationCenterRouting.openedAppSnapshot(from: response)
        // Forward into PushNotificationsClient.events (host wires stream consumer).
        _ = snapshot
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        appPhase.send(PushNotificationCenterRouting.foregroundAppPhase(for: notification))
        completionHandler(PushNotificationCenterRouting.foregroundPresentationOptions)
    }

    func finishPendingResponse() {
        pendingDidReceiveCompletion?()
        pendingDidReceiveCompletion = nil
    }
}
```

Install at launch: `UNUserNotificationCenter.current().delegate = appDelegate.notificationCenterDelegate` (exact wiring mirrors ``PhaseForwarderAppDelegate`` for `AppPhase`).

## Closure checklist (**P-004**)

1. Example implements host delegate and stops relying on package `center.delegate` assignment.
2. `pushNotifications` open-event + `finishOpenedAppFromNotificationResponse` behavior unchanged (ADR **0012**).
3. Delete `LivePushNotificationsCenterDelegate`; budget **8→7**.

## Enforcement (pre-closure)

- [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) § **P-004**
- `audit_product_gates.sh` — **P-004** row
- `audit_unchecked_sendable_ci_holds.sh` — `PushNotificationCenterRouting` + live delegate routing

## Related

- [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1**
- [PRODUCT_GATES.md](./PRODUCT_GATES.md)