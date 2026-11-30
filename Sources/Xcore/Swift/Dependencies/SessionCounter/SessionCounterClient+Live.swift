//
// Xcore
// Copyright © 2022 Xcore
// MIT license, see LICENSE file for details
//

import Foundation
import Combine

extension SessionCounterClient {
    /// Returns the live variant of `SessionCounterClient`.
    public static var live: Self {
        let state = LockIsolated(LiveSessionCounterClient())

        return .init {
            state.withValue { $0.count }
        } increment: {
            state.withValue { $0.increment() }
        }
    }
}

// MARK: - Implementation

private struct LiveSessionCounterClient: Sendable {
    @Dependency(\.pond) private var pond
    @Dependency(\.requestReview) private var requestReview
    private let appStatusTask = LockIsolated<Task<Void, Never>?>(nil)

    fileprivate init() {
        appStatusTask.setValue(Task {
            @Dependency(\.appStatus) var appStatus
            @Dependency(\.pond) var pond
            @Dependency(\.requestReview) var requestReview

            for await status in appStatus.receive.values where status == .session(.unlocked) {
                SessionCounterPondStorage.increment(in: pond)
                SessionCounterPondStorage.requestReviewIfNeeded(in: pond, requestReview: requestReview)
            }
        })
    }

    fileprivate var count: Int {
        SessionCounterPondStorage.count(in: pond)
    }

    fileprivate func increment() {
        SessionCounterPondStorage.increment(in: pond)
        SessionCounterPondStorage.requestReviewIfNeeded(in: pond, requestReview: requestReview)
    }
}