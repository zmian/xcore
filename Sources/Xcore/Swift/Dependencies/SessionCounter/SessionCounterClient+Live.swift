//
// Xcore
// Copyright © 2022 Xcore
// MIT license, see LICENSE file for details
//

import Foundation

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