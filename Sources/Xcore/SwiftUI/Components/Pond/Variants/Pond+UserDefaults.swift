//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation

public struct UserDefaultsPond: Pond, Sendable {
    private let suiteName: String?
    public let id = "userDefaults"

    /// Creates a pond backed by standard or suite ``UserDefaults``.
    ///
    /// - Parameter suiteName: When `nil`, uses `UserDefaults.standard`. Otherwise
    ///   resolves `UserDefaults(suiteName:)` on each access.
    public init(suiteName: String? = nil) {
        self.suiteName = suiteName
    }

    private var userDefaults: UserDefaults {
        guard let suiteName else {
            return .standard
        }
        return UserDefaults(suiteName: suiteName) ?? .standard
    }

    public func get<T: Codable>(_ type: T.Type, _ key: Key) throws -> T? {
        try PondCodableStorage.readValue(
            type,
            storedData: userDefaults.data(forKey: key.id),
            storedString: userDefaults.string(forKey: key.id)
        )
    }

    public func set<T: Codable>(_ key: Key, value: T?) throws {
        try Self.applyWriteTrappingSaveErrors(
            key: key,
            value: value,
            remove: { remove(key) },
            storeData: { userDefaults.set($0, forKey: key.id) },
            storeString: { userDefaults.set($0, forKey: key.id) }
        )
    }

    public func remove(_ key: Key) {
        userDefaults.removeObject(forKey: key.id)
    }

    public func contains(_ key: Key) -> Bool {
        userDefaults.object(forKey: key.id) != nil
    }
}

// MARK: - Dot Syntax Support

extension Pond where Self == UserDefaultsPond {
    /// Returns standard `UserDefaults` variant of `Pond`.
    public static var userDefaults: Self {
        .init()
    }

    /// Returns `UserDefaults` variant of `Pond` for the given suite name.
    public static func userDefaults(suiteName: String) -> Self {
        .init(suiteName: suiteName)
    }
}