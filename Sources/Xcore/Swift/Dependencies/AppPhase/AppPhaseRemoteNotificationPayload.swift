//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation

/// Sendable registration failure captured from `application(_:didFailToRegisterForRemoteNotificationsWithError:)` (ADR 0012 **T-550**).
public struct AppPhaseRemoteNotificationRegistrationFailure: Error, Sendable, Hashable, Equatable, CustomStringConvertible {
    public let domain: String
    public let code: Int
    public let localizedDescription: String

    public init(_ error: Error) {
        let nsError = error as NSError
        domain = nsError.domain
        code = nsError.code
        localizedDescription = nsError.localizedDescription
    }

    public var description: String {
        "NSError(domain: \(domain), code: \(code), \(localizedDescription))"
    }
}

/// SSOT for encoding APNs `userInfo` into a `Sendable` snapshot on `AppPhase` (ADR 0012).
public enum AppPhaseRemoteNotificationPayload: Sendable {
    /// Encodes notification payload for `AppPhase.remoteNotificationReceived(userInfoJSON:)`.
    public static func jsonData(from userInfo: [AnyHashable: Any]) -> Data {
        let plist = stringKeyedPlist(from: userInfo)
        return AppPhasePayloadSnapshotEncoding.jsonData(from: plist) ?? Data()
    }

    /// Decodes notification payload for stream consumers and analytics.
    public static func userInfo(fromJSON data: Data) -> [AnyHashable: Any]? {
        guard let object = AppPhasePayloadSnapshotEncoding.plist(fromJSON: data) else { return nil }
        return Dictionary(uniqueKeysWithValues: object.map { (AnyHashable($0.key), $0.value) })
    }

    private static func stringKeyedPlist(from userInfo: [AnyHashable: Any]) -> [String: Any] {
        userInfo.reduce(into: [String: Any]()) { result, element in
            let key: String?
            switch element.key {
            case let string as String:
                key = string
            case let nsString as NSString:
                key = nsString as String
            default:
                key = nil
            }
            guard let key else { return }
            result[key] = AppPhasePayloadSnapshotEncoding.jsonPlistValue(element.value)
        }
    }
}

extension AppPhase {
    /// Decoded APNs payload when `self` is ``remoteNotificationReceived(userInfoJSON:)``.
    public var remoteNotificationUserInfo: [AnyHashable: Any]? {
        guard case let .remoteNotificationReceived(userInfoJSON) = self else { return nil }
        return AppPhaseRemoteNotificationPayload.userInfo(fromJSON: userInfoJSON)
    }
}