//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation

/// Canonical encoding of values for Pond `set` implementations (T-334).
/// Decode path for Pond `get` sharing lives in `PondCodableStorage.readValue` (T-335).
enum PondCodableWrite {
    case remove
    case data(Data)
    case string(String)
    case json(Data)
}

enum PondCodableStorage {
    static func storesDataDirectly<T>(_ type: T.Type) -> Bool {
        type is Data.Type || type is Optional<Data>.Type
    }

    static func writePayload<T: Codable>(key: Pond.Key, value: T?) throws -> PondCodableWrite {
        if value == nil {
            return .remove
        }
        if let value = value as? Data {
            return .data(value)
        }
        if let string = StringConverter(value)?.get(String.self) {
            return .string(string)
        }
        if let value {
            return .json(try JSONEncoder().encode(value))
        }
        throw PondError.saveFailure(id: key.id, value: value)
    }

    /// Applies `writePayload` through backend storage hooks (T-341); variants must not switch on `PondCodableWrite` locally.
    static func applyWrite<T: Codable>(
        key: Pond.Key,
        value: T?,
        remove: () throws -> Void,
        storeData: (Data) throws -> Void,
        storeString: (String) throws -> Void
    ) throws {
        switch try writePayload(key: key, value: value) {
        case .remove:
            try remove()
        case .data(let data), .json(let data):
            try storeData(data)
        case .string(let string):
            try storeString(string)
        }
    }

    static func readValue<T: Codable>(
        _ type: T.Type,
        storedData: Data?,
        storedString: String?
    ) throws -> T? {
        if storesDataDirectly(type) {
            return storedData as? T
        }
        if let stringValue = storedString {
            return StringConverter(stringValue)?.get(type)
        }
        if let storedData {
            return try JSONDecoder().decode(T.self, from: storedData)
        }
        return nil
    }
}

extension Pond {
    /// Re-throws storage errors; DEBUG trap when a debugger is attached (UserDefaults / Keychain).
    static func debugTrapOnSaveErrorIfNeeded(_ error: Error) throws {
        #if DEBUG
        if AppInfo.isDebuggerAttached {
            fatalError(String(describing: error))
        }
        #endif
        throw error
    }

    /// Persists via `PondCodableStorage.applyWrite`, then `debugTrapOnSaveErrorIfNeeded` on failure (T-343).
    static func applyWriteTrappingSaveErrors<T: Codable>(
        key: Key,
        value: T?,
        remove: () throws -> Void,
        storeData: (Data) throws -> Void,
        storeString: (String) throws -> Void
    ) throws {
        do {
            try PondCodableStorage.applyWrite(
                key: key,
                value: value,
                remove: remove,
                storeData: storeData,
                storeString: storeString
            )
        } catch {
            try debugTrapOnSaveErrorIfNeeded(error)
        }
    }
}