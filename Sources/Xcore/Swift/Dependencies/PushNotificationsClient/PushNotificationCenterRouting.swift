//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

#if canImport(UserNotifications)
import UserNotifications

/// Canonical `UNUserNotificationCenterDelegate` payload routing (ADR 0013 **P-004**).
///
/// Use from a host-owned center delegate after product gate **P-004** closes, or from
/// Host ``UNUserNotificationCenterDelegate`` implementations (package delegate removed **T-717**).
public enum PushNotificationCenterRouting {
    /// Builds ``PushNotificationResponseSnapshot`` for
    /// `userNotificationCenter(_:didReceive:withCompletionHandler:)`.
    public static func openedAppSnapshot(from response: UNNotificationResponse) -> PushNotificationResponseSnapshot {
        PushNotificationResponseSnapshot(response: response)
    }

    /// ``AppPhase`` event for foreground notification `userInfo` (host delegate SSOT).
    public static func foregroundAppPhase(userInfo: [AnyHashable: Any]) -> AppPhase {
        .remoteNotificationReceived(
            userInfoJSON: AppPhaseRemoteNotificationPayload.jsonData(from: userInfo)
        )
    }

    /// ``AppPhase`` event for `userNotificationCenter(_:willPresent:withCompletionHandler:)`.
    public static func foregroundAppPhase(for notification: UNNotification) -> AppPhase {
        foregroundAppPhase(userInfo: notification.request.content.userInfo)
    }

    /// Default banner presentation when the app is foregrounded.
    public static var foregroundPresentationOptions: UNNotificationPresentationOptions {
        [.banner]
    }
}
#endif