//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation

#if canImport(UserNotifications)
import UserNotifications

/// Sendable snapshot for `userNotificationCenter(_:didReceive:withCompletionHandler:)` (ADR 0012).
///
/// The host registers the system completion closure via ``PushNotificationsClient/registerOpenedNotificationResponseCompletion`` until you call
/// ``PushNotificationsClient/finishOpenedAppFromNotificationResponse()``.
public struct PushNotificationResponseSnapshot: Sendable, Hashable {
    public let notificationIdentifier: String
    public let actionIdentifier: String
    public let categoryIdentifier: String?
    public let userInfoJSON: Data

    public init(
        notificationIdentifier: String,
        actionIdentifier: String,
        categoryIdentifier: String?,
        userInfoJSON: Data
    ) {
        self.notificationIdentifier = notificationIdentifier
        self.actionIdentifier = actionIdentifier
        self.categoryIdentifier = categoryIdentifier
        self.userInfoJSON = userInfoJSON
    }

    public init(response: UNNotificationResponse) {
        let content = response.notification.request.content
        self.init(
            notificationIdentifier: response.notification.request.identifier,
            actionIdentifier: response.actionIdentifier,
            categoryIdentifier: content.categoryIdentifier.isEmpty ? nil : content.categoryIdentifier,
            userInfoJSON: AppPhaseRemoteNotificationPayload.jsonData(from: content.userInfo)
        )
    }

    public var userInfo: [AnyHashable: Any]? {
        AppPhaseRemoteNotificationPayload.userInfo(fromJSON: userInfoJSON)
    }
}
#endif