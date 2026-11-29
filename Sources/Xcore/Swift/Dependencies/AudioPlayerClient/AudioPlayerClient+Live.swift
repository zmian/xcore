//
// Xcore
// Copyright © 2022 Xcore
// MIT license, see LICENSE file for details
//

import Foundation
import AVKit

extension AudioPlayerClient {
    /// Returns the live variant of `AudioPlayerClient`.
    public static var live: Self {
        let state = LockIsolated(LiveAudioClient())

        return .init { file in
            state.withValue { $0.play(file) }
        }
    }
}

// MARK: - Implementation

private final class LiveAudioClient: @unchecked Sendable {
    private let lock = NSLock()
    private var audioPlayer: AVAudioPlayer?

    fileprivate func play(_ file: AudioFile) {
        guard
            let url = file.url,
            let player = try? AVAudioPlayer(contentsOf: url)
        else {
            return
        }

        try? AVAudioSession.sharedInstance().setCategory(file.category)
        lock.withLock {
            audioPlayer = player
            player.play()
        }
    }
}