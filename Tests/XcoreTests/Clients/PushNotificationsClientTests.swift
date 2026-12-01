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
                deliverOpenedAppFromNotification: { _ in },
                registerOpenedNotificationResponseCompletion: { _ in }
            )
        } operation: {
            @Dependency(\.pushNotifications) var pushNotifications
            await pushNotifications.register()
        }

        #expect(registered.value)
    }

    @Test
    func deliverOpenedAppFromNotificationForwardsSnapshot() {
        let json = AppPhaseRemoteNotificationPayload.jsonData(from: ["deeplink": "/home"])
        let snapshot = PushNotificationResponseSnapshot(
            notificationIdentifier: "id",
            actionIdentifier: UNNotificationDefaultActionIdentifier,
            categoryIdentifier: nil,
            userInfoJSON: json
        )
        let captured = LockIsolated<PushNotificationResponseSnapshot?>(nil)

        let client = PushNotificationsClient(
            authorizationStatus: { .notDetermined },
            events: { AsyncStream { $0.finish() } },
            register: {},
            unregister: {},
            openAppSettings: {},
            finishOpenedAppFromNotificationResponse: {},
            deliverOpenedAppFromNotification: { captured.setValue($0) },
            registerOpenedNotificationResponseCompletion: { _ in }
        )

        client.deliverOpenedAppFromNotification(snapshot)
        #expect(captured.value == snapshot)
    }

    @Test
    func liveFinishInvokesRegisteredHostCompletion() async {
        let finished = LockIsolated(false)

        await withDependencies {
            $0.pushNotifications = .live
        } operation: {
            @Dependency(\.pushNotifications) var pushNotifications
            pushNotifications.registerOpenedNotificationResponseCompletion { finished.setValue(true) }
            pushNotifications.finishOpenedAppFromNotificationResponse()
            #expect(finished.value)
        }
    }
}
#endif