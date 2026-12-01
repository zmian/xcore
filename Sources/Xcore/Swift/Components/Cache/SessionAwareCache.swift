//
// Xcore
// Copyright © 2019 Xcore
// MIT license, see LICENSE file for details
//

import Combine
import Foundation

/// A session-aware caching mechanism for tracking values during app activity.
///
/// This cache retains values only during an active session. If the app remains
/// in the background for longer than the specified `inactivityDuration`, the
/// cache is cleared, marking the start of a new session.
///
/// It is useful for tracking events that have already been sent to prevent
/// over-firing, such as avoiding duplicate "auto-scrolling carousel display"
/// events.
///
/// **What defines a session?**
///
/// A session is defined as the period during which the app stays in the
/// foreground. If the app is sent to the background for longer than the
/// specified `inactivityDuration`, it is considered a new session, and all
/// cached values are cleared.
///
/// **Usage**
///
/// ```swift
/// let analyticsSessionCache = SessionAwareCache<String>(inactivityDuration: .seconds(30))
/// let event = AppAnalyticsEvent(name: "example_event")
/// if !analyticsSessionCache.insert(event.name) {
///     // Send to the analytics service
///     analytics.track(event)
/// }
/// ```
public struct SessionAwareCache<Value: Sendable & Hashable>: Sendable {
    private let inactivityDuration: Duration
    private let storage: LockIsolated<Set<Value>>
    private let sessionState: LockIsolated<SessionState>

    private struct SessionState {
        var lastActiveTime = ElapsedTime()
        var appPhaseTask: Task<Void, Never>?
    }

    /// Creates an instance of `SessionAwareCache`.
    ///
    /// - Parameter inactivityDuration: The duration after which the session expires
    ///   if the app remains in the background.
    public init(inactivityDuration: Duration = .seconds(30)) {
        let storage = LockIsolated<Set<Value>>([])
        let sessionState = LockIsolated(SessionState())
        let duration = inactivityDuration

        self.inactivityDuration = inactivityDuration
        self.storage = storage
        self.sessionState = sessionState

        sessionState.withValue { state in
            state.appPhaseTask = Task {
                @Dependency(\.appPhase) var appPhase

                for await phase in appPhase.receive.values {
                    switch phase {
                        case .background:
                            sessionState.withValue { $0.lastActiveTime.reset() }
                        case .willEnterForeground:
                            let expired = sessionState.withValue {
                                $0.lastActiveTime.hasElapsed(duration)
                            }
                            if expired {
                                storage.withValue { $0.removeAll() }
                            }
                        default:
                            break
                    }
                }
            }
        }
    }

    /// Inserts the given value in the cache if it is not already present.
    ///
    /// - Parameter value: The value to insert into the cache.
    /// - Returns: `true` if the value is inserted in the cache; otherwise, `false`.
    public func insert(_ value: Value) -> Bool {
        storage.withValue {
            $0.insert(value).inserted
        }
    }

    /// Removes the specified value from the cache.
    ///
    /// - Parameter value: The value to remove from the cache.
    /// - Returns: `true` if the value was removed from the cache; otherwise,
    ///  `false`.
    @discardableResult
    public func remove(_ value: Value) -> Bool {
        storage.withValue {
            $0.remove(value) != nil
        }
    }

    /// Returns a Boolean value that indicates whether the given value exists in the
    /// cache.
    ///
    /// - Parameter value: A value to look for in the cache.
    /// - Returns: `true` if the value exists in the cache; otherwise, `false`.
    public func contains(_ value: Value) -> Bool {
        storage.withValue { $0.contains(value) }
    }
}