//
// Xcore
// Copyright © 2018 Xcore
// MIT license, see LICENSE file for details
//

import Foundation

/// A protocol to enable type safe value association with any of the
/// ``NSObject`` subclasses.
///
/// An example of extending ``Timer`` class with custom `pauseDate` associated
/// value:
///
/// ```swift
/// extension Timer {
///     private enum AssociatedKey {
///         static let pauseDate = AssociatedObjectKey()
///     }
///
///     /// A property indicating the date when the timer was paused.
///     var pauseDate: Date? {
///         get { associatedObject(AssociatedKey.pauseDate) }
///         set { setAssociatedObject(AssociatedKey.pauseDate, value: newValue) }
///     }
/// }
/// ```
public protocol ExtensibleByAssociatedObject {}

/// Stable associated-object token (`static let` only; no mutable `UInt8` globals).
public struct AssociatedObjectKey: @unchecked Sendable {
    fileprivate let pointer: UnsafeRawPointer

    public init() {
        let storage = UnsafeMutableRawPointer.allocate(
            byteCount: 1,
            alignment: MemoryLayout<UInt8>.alignment
        )
        pointer = UnsafeRawPointer(storage)
    }
}

extension ExtensibleByAssociatedObject {
    /// Returns the value associated with a given object for a given key.
    public func associatedObject<Result>(_ key: AssociatedObjectKey) -> Result? {
        objc_getAssociatedObject(self, key.pointer) as? Result
    }

    /// Returns the value associated with a given object for a given key.
    public func associatedObject<Result>(
        _ key: AssociatedObjectKey,
        default defaultValue: @autoclosure () -> Result,
        policy defaultValueAssociationPolicy: AssociationPolicy? = nil
    ) -> Result {
        if let value: Result = associatedObject(key) {
            return value
        }

        let defaultValue = defaultValue()

        if let associationPolicy = defaultValueAssociationPolicy {
            setAssociatedObject(key, value: defaultValue, policy: associationPolicy)
        }

        return defaultValue
    }

    /// Sets an associated value for a given object using a given key and association policy.
    public func setAssociatedObject<Result>(
        _ key: AssociatedObjectKey,
        value: Result?,
        policy associationPolicy: AssociationPolicy = .strong
    ) {
        objc_setAssociatedObject(self, key.pointer, value, associationPolicy.rawValue)
    }
}

// MARK: - AssociationPolicy

/// An enumeration representing the behavior of an association.
public enum AssociationPolicy {
    /// Specifies a weak reference to the associated object.
    case weak

    /// Specifies a strong reference to the associated object.
    ///
    /// The association is not made atomically.
    case strong

    /// Specifies a strong reference to the associated object.
    ///
    /// The association is made atomically.
    case strongAtomic

    /// Specifies that the associated object is copied.
    ///
    /// The association is not made atomically.
    case copy

    /// Specifies that the associated object is copied.
    ///
    /// The association is made atomically.
    case copyAtomic

    /// Returns the underlying value of the association policy.
    fileprivate var rawValue: objc_AssociationPolicy {
        switch self {
            case .weak:
                return .OBJC_ASSOCIATION_ASSIGN
            case .strong:
                return .OBJC_ASSOCIATION_RETAIN_NONATOMIC
            case .strongAtomic:
                return .OBJC_ASSOCIATION_RETAIN
            case .copy:
                return .OBJC_ASSOCIATION_COPY_NONATOMIC
            case .copyAtomic:
                return .OBJC_ASSOCIATION_COPY
        }
    }
}

extension NSObject: ExtensibleByAssociatedObject {}
