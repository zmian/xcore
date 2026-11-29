//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation

/// Canonical encoding of values for Pond `set` implementations (T-334).
enum PondCodableWrite {
    case remove
    case data(Data)
    case string(String)
    case json(Data)
}

enum PondCodableStorage {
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
}