# Push notification center host integration (P-004)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for host-owned `UNUserNotificationCenter.delegate` per [adr/0013-host-notification-center-delegate.md](./adr/0013-host-notification-center-delegate.md). **P-004** closed **T-717** — package `+LiveDelegate` deleted; budget **8→7**.

## Routing SSOT (package)

| API | Use |
| --- | --- |
| `PushNotificationCenterRouting.openedAppSnapshot(from:)` | `didReceive response` → ``PushNotificationResponseSnapshot`` |
| `PushNotificationCenterRouting.foregroundAppPhase(userInfo:)` | `willPresent` → `AppPhase.remoteNotificationReceived` (**T-682**) |
| `PushNotificationCenterRouting.foregroundPresentationOptions` | Pass to `completionHandler` on present |
| ``PushNotificationsClient/finishOpenedAppFromNotificationResponse()`` | After handling `.openedAppFromNotification` |

Package ``live`` does **not** assign `center.delegate` (**T-717**). Host + Example must install a delegate using the sketch below.

## Host live contract

| Step | Host + `LivePushNotificationsClient` |
| --- | --- |
| Launch | Host sets `UNUserNotificationCenter.current().delegate` |
| Open tap | Routing → ``deliverOpenedAppFromNotification`` → `events` stream |
| Foreground present | Routing → `AppPhase` |
| Finish response | ``finishOpenedAppFromNotificationResponse()`` after handling the event |

## Host delegate sketch (app target)

```swift
import UserNotifications
import Xcore

final class AppNotificationCenterDelegate: NSObject, UNUserNotificationCenterDelegate {
    @Dependency(\.pushNotifications) private var pushNotifications
    @Dependency(\.appPhase) private var appPhase

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        pushNotifications.registerOpenedNotificationResponseCompletion(completionHandler)
        let snapshot = PushNotificationCenterRouting.openedAppSnapshot(from: response)
        pushNotifications.deliverOpenedAppFromNotification(snapshot)
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        appPhase.send(PushNotificationCenterRouting.foregroundAppPhase(for: notification))
        completionHandler(PushNotificationCenterRouting.foregroundPresentationOptions)
    }

}

// Consumers call `pushNotifications.finishOpenedAppFromNotificationResponse()` after handling
// `.openedAppFromNotification` (invokes registered host completion when using this sketch).
```

Install at launch: `UNUserNotificationCenter.current().delegate = appDelegate.notificationCenterDelegate`. Default dependency ``liveValue`` is host-only ``.live``. **Example reference (**T-713** / **T-717**):** `Example/Helpers/ExampleAppDelegate.swift` + ``ExampleNotificationCenterDelegate``; ``PhaseForwarderAppDelegate`` (see [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md)).

## Closure checklist (**P-004**)

1. **Done T-713** — Example host delegate + routing.
2. **Done** — ADR **0012** event/finish semantics unchanged.
3. **Done T-717** — `LivePushNotificationsCenterDelegate` removed; budget **8→7**.

## Enforcement (pre-closure)

- [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) § **P-004**
- `audit_product_gates.sh` — **P-004** row
- `audit_unchecked_sendable_ci_holds.sh` — `PushNotificationCenterRouting` + live delegate routing
- `audit_product_gates.sh` — Example **P-004** reference wiring (**T-715**)

## Related

- [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1**
- [PRODUCT_GATES.md](./PRODUCT_GATES.md)