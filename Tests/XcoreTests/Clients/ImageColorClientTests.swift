//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

import SwiftUI
import Testing
@testable import Xcore

struct ImageColorClientTests {
    @Test
    func invokesInjectedExtract() async {
        let invoked = LockIsolated(false)

        let color = await withDependencies {
            $0.imageColor = .init { _ in
                invoked.setValue(true)
                return .red
            }
        } operation: {
            @Dependency(\.imageColor) var imageColor
            return await imageColor(nil)
        }

        #expect(invoked.value)
        #expect(color == .red)
    }
}