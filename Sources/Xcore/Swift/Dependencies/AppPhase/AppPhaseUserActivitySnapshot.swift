//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation
import UIKit

/// `Sendable` hub payload for Handoff / `NSUserActivity` (ADR 0012). Restoration handlers stay on ``PhaseForwarderAppDelegate``.
public struct AppPhaseUserActivitySnapshot: Sendable, Hashable {
    public let activityType: String
    public let title: String?
    public let webpageURL: URL?
    public let targetContentIdentifier: String?
    public let userInfoJSON: Data

    public init(
        activityType: String,
        title: String?,
        webpageURL: URL?,
        targetContentIdentifier: String?,
        userInfoJSON: Data
    ) {
        self.activityType = activityType
        self.title = title
        self.webpageURL = webpageURL
        self.targetContentIdentifier = targetContentIdentifier
        self.userInfoJSON = userInfoJSON
    }

    public init(_ userActivity: NSUserActivity) {
        activityType = userActivity.activityType
        title = userActivity.title
        webpageURL = userActivity.webpageURL
        targetContentIdentifier = userActivity.targetContentIdentifier
        userInfoJSON = AppPhaseRemoteNotificationPayload.jsonData(from: userActivity.userInfo ?? [:])
    }

    public var userInfo: [AnyHashable: Any]? {
        AppPhaseRemoteNotificationPayload.userInfo(fromJSON: userInfoJSON)
    }
}