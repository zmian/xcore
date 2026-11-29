//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation

public struct InMemoryPond: Pond, Sendable {
    private var storage = MutableReferenceBox<[String: any Sendable]>([:])
    public let id = "inMemory"

    public init() {}

    public func get<T: Codable>(_ type: T.Type, _ key: Key) throws -> T? {
        let entry = storage[key.id]
        if type is Data.Type || type is Optional<Data>.Type {
            return entry as? T
        }
        return try PondCodableStorage.readValue(
            type,
            storedData: entry as? Data,
            storedString: entry as? String
        )
    }

    public func set<T: Codable>(_ key: Key, value: T?) throws {
        switch try PondCodableStorage.writePayload(key: key, value: value) {
            case .remove:
                remove(key)
            case .data(let data), .json(let data):
                storage[key.id] = data
            case .string(let string):
                storage[key.id] = string
        }
    }

    public func remove(_ key: Key) {
        storage[key.id] = nil
    }

    public func contains(_ key: Key) -> Bool {
        storage.keys.contains(key.id)
    }

    public func removeAll() {
        storage.value.removeAll()
    }
}

// MARK: - Dot Syntax Support

extension Pond where Self == InMemoryPond {
    /// Returns the inMemory variant of `Pond`.
    public static var inMemory: Self { .init() }
}
