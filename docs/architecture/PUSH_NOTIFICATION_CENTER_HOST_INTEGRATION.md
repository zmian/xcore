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

1. **Opt-in wiring** — **landed T-700:** ``PushNotificationsClient/live(configuration:)`` with ``LiveConfiguration/hostDelegate`` skips package `center.delegate` assignment; dependency ``liveValue`` stays ``.live`` (package delegate) until Example migrates.
2. **Open delivery** — **landed T-690:** ``PushNotificationsClient/deliverOpenedAppFromNotification(snapshot:)`` (live client) emits the same ``Event/openedAppFromNotification(snapshot:)`` event as the package delegate.
3. **Finish** — **landed T-695:** ``registerOpenedNotificationResponseCompletion(_:)`` + ``finishOpenedAppFromNotificationResponse()`` invoke the host `didReceive` completion when registered; otherwise package delegate pending completion (today).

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

Install at launch: `UNUserNotificationCenter.current().delegate = appDelegate.notificationCenterDelegate`. Register live push with host wiring, e.g. `$0.pushNotifications = .live(configuration: .hostDelegate)` in app launch / dependency preparation. **Example reference (**T-713**):** `Example/Helpers/ExampleAppDelegate.swift` + `prepareDependencies` in `Example/App.swift`; ``PhaseForwarderAppDelegate`` + scene-phase forward (see [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md)).

## Closure checklist (**P-004**)

1. Example implements host delegate and stops relying on package `center.delegate` assignment. **Landmark T-713** — `hostDelegate` + `ExampleNotificationCenterDelegate`; package `+LiveDelegate` remains until step 3.
2. `pushNotifications` open-event + `finishOpenedAppFromNotificationResponse` behavior unchanged (ADR **0012**).
3. Delete `LivePushNotificationsCenterDelegate`; budget **8→7**.

## Enforcement (pre-closure)

- [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) § **P-004**
- `audit_product_gates.sh` — **P-004** row
- `audit_unchecked_sendable_ci_holds.sh` — `PushNotificationCenterRouting` + live delegate routing
- `audit_product_gates.sh` — Example **P-004** reference wiring (**T-715**)

## Related

- [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1**
- [PRODUCT_GATES.md](./PRODUCT_GATES.md)