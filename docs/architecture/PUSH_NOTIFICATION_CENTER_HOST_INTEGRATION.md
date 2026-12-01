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

## Package live contract (today)

| Step | `LivePushNotificationsClient` / `LivePushNotificationsCenterDelegate` |
| --- | --- |
| Launch | `UNUserNotificationCenter.current().delegate = centerDelegate` in `init()` |
| Open tap | `openedAppSnapshot` → `openedFromNotification` → `stream.send(.openedAppFromNotification(snapshot:))` |
| Foreground present | `PushNotificationCenterRouting.foregroundAppPhase(for:)` → `appPhase.send` |
| Finish response | ``PushNotificationsClient/finishOpenedAppFromNotificationResponse()`` → `centerDelegate.finishOpenedNotificationResponse()` |

## Required package delta (**P-004**, before delegate deletion)

1. **Opt-in wiring** — `.live` must not assign `center.delegate` when the host owns the center (default may stay package-owned until Example migrates; see ADR **0013**).
2. **Open delivery** — **landed T-690:** ``PushNotificationsClient/deliverOpenedAppFromNotification(snapshot:)`` (live client) emits the same ``Event/openedAppFromNotification(snapshot:)`` event as the package delegate.
3. **Finish** — ``finishOpenedAppFromNotificationResponse()`` must invoke the host delegate's pending `didReceive` completion (or host calls system completion directly per app policy).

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
        pushNotifications.deliverOpenedAppFromNotification(snapshot: snapshot)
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

// Consumers call `pushNotifications.finishOpenedAppFromNotificationResponse()` after handling
// `.openedAppFromNotification` (same contract as today; retargeted to host pending completion).
```

Install at launch: `UNUserNotificationCenter.current().delegate = appDelegate.notificationCenterDelegate`. Combine with ``PhaseForwarderAppDelegate`` (see [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md)) when Example adds `@UIApplicationDelegateAdaptor` — today `Example/App.swift` is SwiftUI-only without a forwarder.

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