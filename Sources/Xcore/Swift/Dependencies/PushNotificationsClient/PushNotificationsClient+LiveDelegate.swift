//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

#if canImport(UserNotifications)
import SwiftUI
import UserNotifications

// MARK: - Center delegate

final class LivePushNotificationsCenterDelegate: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    typealias Event = PushNotificationsClient.Event

    fileprivate let stream: AsyncPassthroughStream<Event>
    @Dependency(\.appPhase) private var appPhase
    private var pendingDidReceiveCompletion: (() -> Void)?
    fileprivate var openedFromNotification: (PushNotificationResponseSnapshot) -> Void = { _ in }

    init(stream: AsyncPassthroughStream<Event>) {
        self.stream = stream
        super.init()
    }

    fileprivate func finishOpenedNotificationResponse() {
        pendingDidReceiveCompletion?()
        pendingDidReceiveCompletion = nil
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let snapshot = PushNotificationResponseSnapshot(response: response)
        pendingDidReceiveCompletion = completionHandler
        openedFromNotification(snapshot)
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        let userInfo = notification.request.content.userInfo
        appPhase.send(.remoteNotificationReceived(
            userInfoJSON: AppPhaseRemoteNotificationPayload.jsonData(from: userInfo)
        ))
        completionHandler([.banner])
    }
}
#endif