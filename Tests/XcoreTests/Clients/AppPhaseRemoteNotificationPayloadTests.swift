//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Testing
import UIKit
@testable import Xcore

struct AppPhaseRemoteNotificationPayloadTests {
    @Test
    func roundTripUserInfo() {
        let userInfo: [AnyHashable: Any] = ["aps": ["alert": "hello"], "id": 42]
        let data = AppPhaseRemoteNotificationPayload.jsonData(from: userInfo)
        let decoded = AppPhaseRemoteNotificationPayload.userInfo(fromJSON: data)
        #expect((decoded?["id"] as? NSNumber)?.intValue == 42)
        #expect((decoded?["aps"] as? [String: Any])?["alert"] as? String == "hello")
    }

    @Test
    func roundTripUserInfoEncodesURLAsString() {
        let url = URL(string: "https://example.com/notify")!
        let userInfo: [AnyHashable: Any] = ["link": url]
        let data = AppPhaseRemoteNotificationPayload.jsonData(from: userInfo)
        let decoded = AppPhaseRemoteNotificationPayload.userInfo(fromJSON: data)
        #expect(decoded?["link"] as? String == url.absoluteString)
    }

    @Test
    func appPhaseUserInfoAccessor() {
        let userInfo: [AnyHashable: Any] = ["k": "v"]
        let phase = AppPhase.remoteNotificationReceived(
            userInfoJSON: AppPhaseRemoteNotificationPayload.jsonData(from: userInfo)
        )
        #expect(phase.remoteNotificationUserInfo?["k"] as? String == "v")
    }

    @Test
    func remoteNotificationRegistrationFailureSnapshot() {
        struct SampleError: Error, LocalizedError {
            var errorDescription: String? { "device token unavailable" }
        }
        let failure = AppPhaseRemoteNotificationRegistrationFailure(SampleError())
        let phase = AppPhase.remoteNotificationsRegistered(.failure(failure))
        guard case let .remoteNotificationsRegistered(.failure(decoded)) = phase else {
            Issue.record("expected failure case")
            return
        }
        #expect(decoded.localizedDescription == failure.localizedDescription)
    }

    @Test
    func launchAndOpenURLPayloadRoundTrip() {
        let launch: [UIApplication.LaunchOptionsKey: Any] = [.url: URL(string: "https://example.com")!]
        let launchJSON = AppPhaseLaunchOptionsPayload.jsonData(from: launch)
        let phaseLaunch = AppPhase.launched(launchOptionsJSON: launchJSON)
        #expect(phaseLaunch.launchOptions?[.url] as? URL == launch[.url] as? URL)

        let openOptions: [UIApplication.OpenURLOptionsKey: Any] = [.sourceApplication: "com.example"]
        let openJSON = AppPhaseOpenURLOptionsPayload.jsonData(from: openOptions)
        let phaseOpen = AppPhase.openURL(URL(string: "xcore://open")!, optionsJSON: openJSON)
        #expect(phaseOpen.openURLOptions?[.sourceApplication] as? String == "com.example")
    }

    @Test
    func userActivitySnapshot() {
        let activity = NSUserActivity(activityType: "com.example.view")
        activity.title = "Item"
        activity.userInfo = ["id": 1]
        let snapshot = AppPhaseUserActivitySnapshot(activity)
        let phase = AppPhase.continueUserActivity(snapshot)
        guard case let .continueUserActivity(decoded) = phase else {
            Issue.record("expected continueUserActivity case")
            return
        }
        #expect(decoded.activityType == "com.example.view")
        #expect((decoded.userInfo?["id"] as? NSNumber)?.intValue == 1)
    }
}
