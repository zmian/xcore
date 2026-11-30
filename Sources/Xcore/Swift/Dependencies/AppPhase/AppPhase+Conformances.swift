//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import SwiftUI

// MARK: - Convenience

extension AppPhase {
    public init?(_ phase: ScenePhase) {
        switch phase {
            case .active:
                self = .active
            case .inactive:
                self = .inactive
            case .background:
                self = .background
            @unknown default:
                return nil
        }
    }
}

// MARK: - CustomStringConvertible

extension AppPhase {
    public var description: String {
        switch self {
            case .launched:
                "launched"
            case .active:
                "active"
            case .inactive:
                "inactive"
            case .background:
                "background"
            case .willEnterForeground:
                "willEnterForeground"
            case .willTerminate:
                "willTerminate"
            case .memoryWarning:
                "memoryWarning"
            case .significantTimeChange:
                "significantTimeChange"
            case .protectedDataDidBecomeAvailable:
                "protectedDataDidBecomeAvailable"
            case let .remoteNotificationsRegistered(.success(token)):
                "remoteNotificationsRegistered(.success(\(token.hexEncodedString())))"
            case let .remoteNotificationsRegistered(.failure(error)):
                "remoteNotificationsRegistered(.failure(\(error)))"
            case .remoteNotificationReceived:
                "remoteNotificationReceived"
            case let .openURL(url, optionsJSON):
                "openURL(\(url), optionsJSON: \(optionsJSON.count) bytes)"
            case let .continueUserActivity(userActivity, _):
                "continueUserActivity(\(userActivity), handler: ())"
        }
    }
}

// MARK: - CustomAnalyticsValueConvertible

extension AppPhase: CustomAnalyticsValueConvertible {
    public var analyticsValue: String {
        switch self {
            case .launched:
                "launched"
            case .active:
                "active"
            case .inactive:
                "inactive"
            case .background:
                "background"
            case .willEnterForeground:
                "will_enter_foreground"
            case .willTerminate:
                "will_terminate"
            case .memoryWarning:
                "memory_warning"
            case .significantTimeChange:
                "significant_time_change"
            case .protectedDataDidBecomeAvailable:
                "protected_data_did_become_available"
            case .remoteNotificationsRegistered(.success):
                "remote_notifications_registered_success"
            case let .remoteNotificationsRegistered(.failure(error)):
                "remote_notifications_registered_error_\(error.code)"
            case .remoteNotificationReceived:
                "remote_notification_received"
            case .openURL:
                "open_url"
            case .continueUserActivity:
                "continue_user_activity"
        }
    }
}

// MARK: - Equatable

extension AppPhase {
    public static func ==(lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
            case
            (.launched, .launched),
            (.active, .active),
            (.inactive, .inactive),
            (.background, .background),
            (.willEnterForeground, .willEnterForeground),
            (.willTerminate, .willTerminate),
            (.memoryWarning, .memoryWarning),
            (.significantTimeChange, .significantTimeChange),
            (.protectedDataDidBecomeAvailable, .protectedDataDidBecomeAvailable):
                return true
            case let (.remoteNotificationsRegistered(lhs), .remoteNotificationsRegistered(rhs)):
                return lhs == rhs
            case let (.remoteNotificationReceived(lhs), .remoteNotificationReceived(rhs)):
                return lhs == rhs
            case let (.openURL(lhs, lhsOptionsJSON), .openURL(rhs, rhsOptionsJSON)):
                return lhs == rhs && lhsOptionsJSON == rhsOptionsJSON
            case let (.continueUserActivity(lhsActivity, lhsBlock), .continueUserActivity(rhsActivity, rhsBlock)):
                return lhsActivity == rhsActivity && String(reflecting: lhsBlock) == String(reflecting: rhsBlock)
            default:
                return false
        }
    }
}

// MARK: - Hashable

extension AppPhase {
    public func hash(into hasher: inout Hasher) {
        switch self {
            case .launched,
                 .active,
                 .inactive,
                 .background,
                 .willEnterForeground,
                 .willTerminate,
                 .memoryWarning,
                 .significantTimeChange,
                 .protectedDataDidBecomeAvailable:
                hasher.combine(description)
            case let .remoteNotificationsRegistered(value):
                hasher.combine(value)
            case let .remoteNotificationReceived(value):
                hasher.combine(value)
            case let .openURL(url, optionsJSON):
                hasher.combine(url)
                hasher.combine(optionsJSON)
            case let .continueUserActivity(activity, block):
                hasher.combine(activity)
                hasher.combine(String(reflecting: block))
        }
    }
}