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
        let client = LiveSessionCounterClient()

        return .init {
            client.count
        } increment: {
            client.increment()
        }
    }
}

// MARK: - Implementation

private final class LiveSessionCounterClient: @unchecked Sendable {
    @Dependency(\.pond) private var pond
    @Dependency(\.appStatus) private var appStatus
    @Dependency(\.requestReview) private var requestReview
    private let appStatusTask = LockIsolated<Task<Void, Never>?>(nil)

    fileprivate init() {
        addObserver()
    }

    deinit {
        appStatusTask.withValue { $0?.cancel() }
    }

    private func addObserver() {
        appStatusTask.setValue(Task {
            for await appStatus in appStatus.receive.values where appStatus == .session(.unlocked) {
                increment()
            }
        })
    }

    public var count: Int {
        SessionCounterPondStorage.count(in: pond)
    }

    public func increment() {
        SessionCounterPondStorage.increment(in: pond)
        requestReviewIfNeeded()
    }

    private func requestReviewIfNeeded() {
        let multipleOfValue = FeatureFlag.reviewPromptVisitMultipleOf

        guard
            multipleOfValue > 0,
            count > 0,
            count.isMultiple(of: multipleOfValue)
        else {
            return
        }

        requestReview()
    }
}
