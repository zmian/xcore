//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

#if canImport(UserNotifications)
import Testing
import UserNotifications
@testable import Xcore

struct PushNotificationsClientTests {
    @Test
    func invokesInjectedRegister() async {
        let registered = LockIsolated(false)

        await withDependencies {
            $0.pushNotifications = .init(
                authorizationStatus: { .notDetermined },
                events: { AsyncStream { $0.finish() } },
                register: { registered.setValue(true) },
                unregister: {},
                openAppSettings: {},
                finishOpenedAppFromNotificationResponse: {},
                deliverOpenedAppFromNotification: { _ in }
            )
        } operation: {
            @Dependency(\.pushNotifications) var pushNotifications
            await pushNotifications.register()
        }

        #expect(registered.value)
    }

    @Test
    func deliverOpenedAppFromNotificationEmitsOnEvents() async {
        let json = AppPhaseRemoteNotificationPayload.jsonData(from: ["deeplink": "/home"])
        let snapshot = PushNotificationResponseSnapshot(
            notificationIdentifier: "id",
            actionIdentifier: UNNotificationDefaultActionIdentifier,
            categoryIdentifier: nil,
            userInfoJSON: json
        )

        await withDependencies {
            $0.pushNotifications = .live
        } operation: {
            @Dependency(\.pushNotifications) var pushNotifications

            let receive = Task<PushNotificationResponseSnapshot?, Never> {
                for await event in pushNotifications.events() {
                    if case let .openedAppFromNotification(received) = event {
                        return received
                    }
                }
                return nil
            }

            pushNotifications.deliverOpenedAppFromNotification(snapshot: snapshot)

            let received = await receive.value
            #expect(received == snapshot)
        }
    }
}
#endif