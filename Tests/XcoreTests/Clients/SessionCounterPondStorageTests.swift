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
}