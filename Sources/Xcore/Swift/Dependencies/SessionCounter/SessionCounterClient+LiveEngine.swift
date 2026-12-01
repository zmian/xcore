//
// Xcore
// Copyright © 2022 Xcore
// MIT license, see LICENSE file for details
//

import Foundation
import Combine

// MARK: - Implementation

struct LiveSessionCounterClient: Sendable {
    @Dependency(\.pond) private var pond
    @Dependency(\.requestReview) private var requestReview
    private let appStatusTask = LockIsolated<Task<Void, Never>?>(nil)

    init() {
        appStatusTask.setValue(Task {
            @Dependency(\.appStatus) var appStatus
            @Dependency(\.pond) var pond
            @Dependency(\.requestReview) var requestReview

            for await status in appStatus.receive.values where status == .session(.unlocked) {
                SessionCounterPondStorage.incrementAndRequestReviewIfNeeded(in: pond, requestReview: requestReview)
            }
        })
    }

    var count: Int {
        SessionCounterPondStorage.count(in: pond)
    }

    func increment() {
        SessionCounterPondStorage.incrementAndRequestReviewIfNeeded(in: pond, requestReview: requestReview)
    }
}