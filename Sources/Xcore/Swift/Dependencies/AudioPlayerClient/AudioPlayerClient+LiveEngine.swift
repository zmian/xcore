//
// Xcore
// Copyright © 2022 Xcore
// MIT license, see LICENSE file for details
//

import Foundation
import AVKit

// MARK: - Implementation

final class LiveAudioClient: Sendable {
    func play(_ file: AudioFile) {
        Task { @MainActor in
            LiveAudioPlayerSession.play(file)
        }
    }
}

@MainActor
private enum LiveAudioPlayerSession {
    private static var audioPlayer: AVAudioPlayer?

    static func play(_ file: AudioFile) {
        guard
            let url = file.url,
            let player = try? AVAudioPlayer(contentsOf: url)
        else {
            return
        }

        try? AVAudioSession.sharedInstance().setCategory(file.category)
        audioPlayer = player
        player.play()
    }
}