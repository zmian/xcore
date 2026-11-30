//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Testing
@testable import Xcore

struct AppPhaseRemoteNotificationPayloadTests {
    @Test
    func roundTripUserInfo() {
        let userInfo: [AnyHashable: Any] = ["aps": ["alert": "hello"], "id": 42]
        let data = AppPhaseRemoteNotificationPayload.jsonData(from: userInfo)
        let decoded = AppPhaseRemoteNotificationPayload.userInfo(fromJSON: data)
        #expect(decoded?["id"] as? Int == 42)
        #expect((decoded?["aps"] as? [String: Any])?["alert"] as? String == "hello")
    }

    @Test
    func appPhaseUserInfoAccessor() {
        let userInfo: [AnyHashable: Any] = ["k": "v"]
        let phase = AppPhase.remoteNotificationReceived(
            userInfoJSON: AppPhaseRemoteNotificationPayload.jsonData(from: userInfo)
        )
        #expect(phase.remoteNotificationUserInfo?["k"] as? String == "v")
    }
}