//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

#if os(iOS)
import SwiftUI
import UserNotifications
import Xcore

/// Forwards UIKit lifecycle into ``AppPhaseClient`` and owns the notification center delegate (**P-004**).
final class ExampleAppDelegate: PhaseForwarderAppDelegate {
    let notificationCenterDelegate = ExampleNotificationCenterDelegate()

    @Dependency(\.appPhase) private var appPhase

    override init() {
        super.init()
        send = { [weak self] in
            self?.appPhase.send($0)
        }
    }

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = notificationCenterDelegate
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    func forwardScenePhase(_ phase: ScenePhase) {
        AppPhase(phase).map(appPhase.send)
    }
}

/// Host `UNUserNotificationCenterDelegate` (**P-004**); see package push integration SSOT.
final class ExampleNotificationCenterDelegate: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    @Dependency(\.pushNotifications) private var pushNotifications
    @Dependency(\.appPhase) private var appPhase
    private var pendingDidReceiveCompletion: (() -> Void)?

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        pendingDidReceiveCompletion = completionHandler
        pushNotifications.registerOpenedNotificationResponseCompletion { [weak self] in
            self?.pendingDidReceiveCompletion?()
            self?.pendingDidReceiveCompletion = nil
        }
        let snapshot = PushNotificationCenterRouting.openedAppSnapshot(from: response)
        pushNotifications.deliverOpenedAppFromNotification(snapshot)
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        appPhase.send(PushNotificationCenterRouting.foregroundAppPhase(for: notification))
        completionHandler(PushNotificationCenterRouting.foregroundPresentationOptions)
    }
}
#endif