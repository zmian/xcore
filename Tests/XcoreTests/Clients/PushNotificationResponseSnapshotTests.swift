//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

#if canImport(UserNotifications)
import Testing
import UserNotifications
@testable import Xcore

struct PushNotificationResponseSnapshotTests {
    @Test
    func userInfoRoundTrip() {
        let payload: [AnyHashable: Any] = ["aps": ["alert": "Hi"], "deeplink": "/home"]
        let json = AppPhaseRemoteNotificationPayload.jsonData(from: payload)
        let snapshot = PushNotificationResponseSnapshot(
            notificationIdentifier: "id",
            actionIdentifier: UNNotificationDefaultActionIdentifier,
            categoryIdentifier: nil,
            userInfoJSON: json
        )

        #expect(snapshot.userInfo?["deeplink"] as? String == "/home")
        #expect(snapshot == snapshot)
    }
}
#endif