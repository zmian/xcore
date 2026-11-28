//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

import Testing
@testable import Xcore

struct RequestReviewClientTests {
    @Test
    func invokesInjectedRequest() {
        let count = LockIsolated(0)

        withDependencies {
            $0.requestReview = .init {
                count.setValue(count.value + 1)
            }
        } operation: {
            @Dependency(\.requestReview) var requestReview
            requestReview()
            requestReview()
        }

        #expect(count.value == 2)
    }
}