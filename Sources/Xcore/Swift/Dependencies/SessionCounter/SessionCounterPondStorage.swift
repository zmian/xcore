//
// Xcore
// Copyright © 2022 Xcore
// MIT license, see LICENSE file for details
//

import Foundation

/// Canonical Pond persistence for `SessionCounterClient.live` (key: `sessionCount`).
enum SessionCounterPondStorage {
    private static let countKey = PondKey.userDefaults("sessionCountKey")

    static func count(in pond: Pond) -> Int {
        pond.get(countKey, default: 0)
    }

    static func increment(in pond: Pond) {
        let currentValue = count(in: pond)
        try? pond.set(countKey, value: currentValue + 1)
    }

    /// Increments the persisted count, then applies visit-multiple review gating.
    static func incrementAndRequestReviewIfNeeded(
        in pond: Pond,
        requestReview: RequestReviewClient
    ) {
        increment(in: pond)
        requestReviewIfNeeded(in: pond, requestReview: requestReview)
    }

    /// Requests an App Store review when the persisted session count matches
    /// `FeatureFlag.reviewPromptVisitMultipleOf` (and `RequestReviewClient.live`
    /// still honors `FeatureFlag.reviewPromptEnabled`).
    static func requestReviewIfNeeded(
        in pond: Pond,
        requestReview: RequestReviewClient
    ) {
        let multipleOfValue = FeatureFlag.reviewPromptVisitMultipleOf
        let sessionCount = count(in: pond)

        guard
            multipleOfValue > 0,
            sessionCount > 0,
            sessionCount.isMultiple(of: multipleOfValue)
        else {
            return
        }

        requestReview()
    }
}