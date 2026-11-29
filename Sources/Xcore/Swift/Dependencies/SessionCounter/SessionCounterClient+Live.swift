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
        var client = LiveSessionCounterClient()
        client.startObserving()

        return .init {
            client.count
        } increment: {
            client.increment()
        }
    }
}

// MARK: - Implementation

private struct LiveSessionCounterClient: Sendable {
    @Dependency(\.pond) private var pond
    @Dependency(\.appStatus) private var appStatus
    @Dependency(\.requestReview) private var requestReview
    private let appStatusTask = LockIsolated<Task<Void, Never>?>(nil)

    fileprivate init() {}

    fileprivate func startObserving() {
        appStatusTask.setValue(Task {
            @Dependency(\.appStatus) var appStatus
            @Dependency(\.pond) var pond
            @Dependency(\.requestReview) var requestReview

            for await status in appStatus.receive.values where status == .session(.unlocked) {
                SessionCounterPondStorage.increment(in: pond)
                Self.requestReviewIfNeeded(pond: pond, requestReview: requestReview)
            }
        })
    }

    fileprivate var count: Int {
        SessionCounterPondStorage.count(in: pond)
    }

    fileprivate func increment() {
        SessionCounterPondStorage.increment(in: pond)
        Self.requestReviewIfNeeded(pond: pond, requestReview: requestReview)
    }

    private static func requestReviewIfNeeded(
        pond: Pond,
        requestReview: RequestReviewClient
    ) {
        let multipleOfValue = FeatureFlag.reviewPromptVisitMultipleOf

        guard
            multipleOfValue > 0,
            SessionCounterPondStorage.count(in: pond) > 0,
            SessionCounterPondStorage.count(in: pond).isMultiple(of: multipleOfValue)
        else {
            return
        }

        requestReview()
    }
}