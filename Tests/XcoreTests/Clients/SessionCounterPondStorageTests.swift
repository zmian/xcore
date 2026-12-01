//
// Xcore
// Copyright © 2022 Xcore
// MIT license, see LICENSE file for details
//

import Testing
@testable import Xcore

@Suite(.serialized)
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
        FeatureFlag.setValue("10", forKey: FeatureFlag.key("reviewPromptVisitMultipleOf"))
        defer { FeatureFlag.resetProviders() }

        let pond: any Pond = InMemoryPond()
        let requested = LockIsolated(false)
        let client = RequestReviewClient { requested.setValue(true) }

        SessionCounterPondStorage.requestReviewIfNeeded(in: pond, requestReview: client)

        #expect(requested.value == false)
    }

    @Test
    func requestReviewSkipsWhenSessionCountNotOnVisitMultiple() {
        FeatureFlag.setValue("10", forKey: FeatureFlag.key("reviewPromptVisitMultipleOf"))
        defer { FeatureFlag.resetProviders() }

        let pond: any Pond = InMemoryPond()
        for _ in 0 ..< 9 {
            SessionCounterPondStorage.increment(in: pond)
        }

        let requested = LockIsolated(false)
        let client = RequestReviewClient { requested.setValue(true) }

        SessionCounterPondStorage.requestReviewIfNeeded(in: pond, requestReview: client)

        #expect(requested.value == false)
    }

    @Test
    func incrementAndRequestReviewIfNeededFiresReviewOnVisitMultiple() {
        FeatureFlag.setValue("2", forKey: FeatureFlag.key("reviewPromptVisitMultipleOf"))
        defer { FeatureFlag.resetProviders() }

        let pond: any Pond = InMemoryPond()
        let requested = LockIsolated(false)
        let client = RequestReviewClient { requested.setValue(true) }

        SessionCounterPondStorage.incrementAndRequestReviewIfNeeded(in: pond, requestReview: client)
        SessionCounterPondStorage.incrementAndRequestReviewIfNeeded(in: pond, requestReview: client)

        #expect(SessionCounterPondStorage.count(in: pond) == 2)
        #expect(requested.value == true)
    }

    @Test
    func requestReviewWhenSessionCountReachesVisitMultiple() {
        FeatureFlag.setValue("3", forKey: FeatureFlag.key("reviewPromptVisitMultipleOf"))
        defer { FeatureFlag.resetProviders() }

        let pond: any Pond = InMemoryPond()

        for _ in 0 ..< 3 {
            SessionCounterPondStorage.increment(in: pond)
        }

        let requested = LockIsolated(false)
        let client = RequestReviewClient { requested.setValue(true) }

        SessionCounterPondStorage.requestReviewIfNeeded(in: pond, requestReview: client)

        #expect(requested.value == true)
    }
}