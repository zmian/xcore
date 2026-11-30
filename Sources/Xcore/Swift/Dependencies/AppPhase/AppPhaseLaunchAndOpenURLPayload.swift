//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation
import UIKit

/// SSOT for `Sendable` snapshots of UIKit launch and open-URL payloads on `AppPhase` (ADR 0012).
public enum AppPhaseLaunchOptionsPayload: Sendable {
    public static func jsonData(from launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Data? {
        guard let launchOptions else { return nil }
        let plist = launchOptions.reduce(into: [String: Any]()) { result, pair in
            result[pair.key.rawValue] = AppPhasePayloadSnapshotEncoding.jsonPlistValue(pair.value)
        }
        return AppPhasePayloadSnapshotEncoding.jsonData(from: plist)
    }

    public static func launchOptions(fromJSON data: Data?) -> [UIApplication.LaunchOptionsKey: Any]? {
        guard let data, !data.isEmpty, let object = AppPhasePayloadSnapshotEncoding.plist(fromJSON: data) else {
            return nil
        }
        return Dictionary(uniqueKeysWithValues: object.map { key, value in
            let launchKey = UIApplication.LaunchOptionsKey(rawValue: key)
            return (launchKey, AppPhasePayloadSnapshotEncoding.launchOptionsPlistValue(value, for: launchKey))
        })
    }
}

public enum AppPhaseOpenURLOptionsPayload: Sendable {
    public static func jsonData(from options: [UIApplication.OpenURLOptionsKey: Any]) -> Data {
        let plist = options.reduce(into: [String: Any]()) { result, pair in
            result[pair.key.rawValue] = AppPhasePayloadSnapshotEncoding.jsonPlistValue(pair.value)
        }
        return AppPhasePayloadSnapshotEncoding.jsonData(from: plist) ?? Data()
    }

    public static func openURLOptions(fromJSON data: Data) -> [UIApplication.OpenURLOptionsKey: Any] {
        guard !data.isEmpty, let object = AppPhasePayloadSnapshotEncoding.plist(fromJSON: data) else {
            return [:]
        }
        return Dictionary(uniqueKeysWithValues: object.map { key, value in
            let optionKey = UIApplication.OpenURLOptionsKey(rawValue: key)
            return (optionKey, value)
        })
    }
}

enum AppPhasePayloadSnapshotEncoding {
    /// Values safe for `JSONSerialization` (e.g. `URL` → absolute string).
    static func jsonPlistValue(_ value: Any) -> Any {
        switch value {
        case let url as URL:
            return url.absoluteString
        case let url as NSURL:
            return url.absoluteString ?? ""
        case let dict as [String: Any]:
            return dict.mapValues { jsonPlistValue($0) }
        case let array as [Any]:
            return array.map { jsonPlistValue($0) }
        default:
            return value
        }
    }

    static func jsonData(from plist: [String: Any]) -> Data? {
        if let data = try? JSONSerialization.data(withJSONObject: plist, options: []) {
            return data
        }
        return try? PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0)
    }

    static func plist(fromJSON data: Data) -> [String: Any]? {
        if let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            return object
        }
        return try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
    }

    static func launchOptionsPlistValue(_ value: Any, for key: UIApplication.LaunchOptionsKey) -> Any {
        if key == .url {
            return coerceURL(value)
        }
        return value
    }

    private static func coerceURL(_ value: Any) -> Any {
        if let url = value as? URL {
            return url
        }
        if let string = value as? String, let url = URL(string: string) {
            return url
        }
        return value
    }
}

extension AppPhase {
    /// Decoded launch options when `self` is ``launched(launchOptionsJSON:)``.
    public var launchOptions: [UIApplication.LaunchOptionsKey: Any]? {
        guard case let .launched(launchOptionsJSON) = self else { return nil }
        return AppPhaseLaunchOptionsPayload.launchOptions(fromJSON: launchOptionsJSON)
    }

    /// Decoded open-URL options when `self` is ``openURL(_:optionsJSON:)``.
    public var openURLOptions: [UIApplication.OpenURLOptionsKey: Any]? {
        guard case let .openURL(_, optionsJSON) = self else { return nil }
        return AppPhaseOpenURLOptionsPayload.openURLOptions(fromJSON: optionsJSON)
    }
}