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
}
#endif