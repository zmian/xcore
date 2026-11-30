//
// Xcore
// Copyright © 2022 Xcore
// MIT license, see LICENSE file for details
//

import Foundation
import AVKit

// MARK: - Implementation

final class LiveAudioClient: @unchecked Sendable {
    private let lock = NSLock()
    private var audioPlayer: AVAudioPlayer?

    func play(_ file: AudioFile) {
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