//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

#if canImport(UserNotifications)
import Testing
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
                finishOpenedAppFromNotificationResponse: {}
            )
        } operation: {
            @Dependency(\.pushNotifications) var pushNotifications
            await pushNotifications.register()
        }

        #expect(registered.value)
    }
}
#endif