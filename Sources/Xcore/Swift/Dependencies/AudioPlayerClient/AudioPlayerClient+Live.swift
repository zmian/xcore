//
// Xcore
// Copyright © 2022 Xcore
// MIT license, see LICENSE file for details
//

import Foundation

extension AudioPlayerClient {
    /// Returns the live variant of `AudioPlayerClient`.
    public static var live: Self {
        let state = LockIsolated(LiveAudioClient())

        return .init { file in
            state.withValue { $0.play(file) }
        }
    }
}