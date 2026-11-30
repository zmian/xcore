//
// Xcore
// Copyright © 2022 Xcore
// MIT license, see LICENSE file for details
//

import Testing
@testable import Xcore

struct SessionCounterPondStorageTests {
    @Test
    func countAndIncrementOnInMemoryPond() {
        let pond: any Pond = InMemoryPond()
        #expect(SessionCounterPondStorage.count(in: pond) == 0)
        SessionCounterPondStorage.increment(in: pond)
        #expect(SessionCounterPondStorage.count(in: pond) == 1)
        SessionCounterPondStorage.increment(in: pond)
        #expect(SessionCounterPondStorage.count(in: pond) == 2)
    }

    @Test
    func requestReviewSkipsWhenSessionCountIsZero() {
        let pond: any Pond = InMemoryPond()
        let requested = LockIsolated(false)
        let client = RequestReviewClient { requested.setValue(true) }

        SessionCounterPondStorage.requestReviewIfNeeded(in: pond, requestReview: client)

        #expect(requested.value == false)
    }

    @Test
    func requestReviewWhenSessionCountReachesVisitMultiple() {
        let pond: any Pond = InMemoryPond()
        let multiple = FeatureFlag.reviewPromptVisitMultipleOf
        guard multiple > 0 else {
            return
        }

        for _ in 0 ..< multiple {
            SessionCounterPondStorage.increment(in: pond)
        }

        let requested = LockIsolated(false)
        let client = RequestReviewClient { requested.setValue(true) }

        SessionCounterPondStorage.requestReviewIfNeeded(in: pond, requestReview: client)

        #expect(requested.value == true)
    }
}