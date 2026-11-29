//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation
@preconcurrency import KeychainAccess

public struct KeychainPond: Pond {
    private let keychain: Keychain
    public let id = "keychain"

    public init(_ keychain: Keychain) {
        self.keychain = keychain
    }

    public func get<T: Codable>(_ type: T.Type, _ key: Key) throws -> T? {
        if PondCodableStorage.storesDataDirectly(type) {
            return try keychain.getData(key.id) as? T
        }
        return try PondCodableStorage.readValue(
            type,
            storedData: try keychain.getData(key.id),
            storedString: keychain[key.id]
        )
    }

    public func set<T: Codable>(_ key: Key, value: T?) throws {
        do {
            try PondCodableStorage.applyWrite(
                key: key,
                value: value,
                remove: { remove(key) },
                storeData: { try keychain.set($0, key: key.id) },
                storeString: { try keychain.set($0, key: key.id) }
            )
        } catch {
            try Self.debugTrapOnSaveErrorIfNeeded(error)
        }
    }

    public func contains(_ key: Key) -> Bool {
        do {
            return try keychain.contains(key.id, withoutAuthenticationUI: true)
        } catch {
            return false
        }
    }

    public func remove(_ key: Key) {
        try? keychain.remove(key.id)
    }

    public func removeAll() {
        try? keychain.removeAll()
    }

    public func allItems() -> [[String: Any]] {
        keychain.allItems()
    }

    public func allKeys() -> [String] {
        keychain.allKeys()
    }
}

// MARK: - Dot Syntax Support

extension Pond where Self == KeychainPond {
    /// Returns `Keychain` variant of `Pond`.
    public static func keychain(_ keychain: Keychain) -> Self {
        .init(keychain)
    }
}
