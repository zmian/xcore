//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation

public struct FormatterCodingFormatStyle<Output>: CodingFormatStyle, Sendable {
    private let formatter: LockIsolated<Formatter>

    fileprivate init(_ formatter: Formatter) {
        self.formatter = LockIsolated(formatter)
    }

    public func decode(_ value: String) throws -> Output {
        try formatter.withValue { formatter in
            var obj: AnyObject?
            formatter.getObjectValue(&obj, for: value, errorDescription: nil)

            guard let value = obj as? Output else {
                throw CodingFormatStyleError.invalidValue
            }

            return value
        }
    }

    public func encode(_ value: Output) throws -> String {
        try formatter.withValue { formatter in
            guard let encoded = formatter.string(for: value) else {
                throw CodingFormatStyleError.invalidValue
            }

            return encoded
        }
    }
}

// MARK: - Convenience

extension DecodingFormatStyle {
    public static func formatter<Output>(_ formatter: Formatter) -> Self
        where Self == FormatterCodingFormatStyle<Output>
    {
        Self(formatter)
    }
}

extension EncodingFormatStyle {
    public static func formatter<Output>(_ formatter: Formatter) -> Self
        where Self == FormatterCodingFormatStyle<Output>
    {
        .init(formatter)
    }
}