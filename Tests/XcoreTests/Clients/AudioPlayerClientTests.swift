//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

import AVKit
import Testing
@testable import Xcore

struct AudioPlayerClientTests {
    @Test
    func forwardsFileToInjectedPlay() {
        let played = LockIsolated<AudioFile?>(nil)
        let file = AudioFile(url: URL(string: "https://example.com/a.mp3"), category: .ambient)

        withDependencies {
            $0.audioPlayer = .init { played.setValue($0) }
        } operation: {
            @Dependency(\.audioPlayer) var audioPlayer
            audioPlayer.play(file)
        }

        #expect(played.value == file)
    }
}