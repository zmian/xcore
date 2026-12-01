//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

#if canImport(UserNotifications)
import Testing
import UserNotifications
@testable import Xcore

struct PushNotificationCenterRoutingTests {
    @Test
    func foregroundPresentationUsesBanner() {
        #expect(PushNotificationCenterRouting.foregroundPresentationOptions == [.banner])
    }

    @Test
    func foregroundAppPhaseRoundTripsUserInfo() {
        let payload: [AnyHashable: Any] = ["aps": ["alert": "Hi"], "deeplink": "/home"]
        let phase = PushNotificationCenterRouting.foregroundAppPhase(userInfo: payload)
        guard case let .remoteNotificationReceived(userInfoJSON) = phase else {
            Issue.record("Expected remoteNotificationReceived")
            return
        }
        let userInfo = AppPhaseRemoteNotificationPayload.userInfo(fromJSON: userInfoJSON)
        #expect(userInfo?["deeplink"] as? String == "/home")
    }
}
#endif