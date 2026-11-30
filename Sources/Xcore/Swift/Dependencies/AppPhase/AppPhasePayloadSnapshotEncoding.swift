//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation
import UIKit

/// Shared JSON/plist encoding for ADR 0012 `AppPhase` snapshots (**T-575**).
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