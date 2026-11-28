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
}