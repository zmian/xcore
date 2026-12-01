//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

#if canImport(UIKit)
import Testing
import UIKit
@testable import Xcore

struct QRCodeClientTests {
    @Test
    func forwardsStringToInjectedGenerator() throws {
        let payload = LockIsolated<String?>(nil)

        try withDependencies {
            $0.qrCode = .init { string in
                payload.setValue(string)
                return UIImage()
            }
        } operation: {
            @Dependency(\.qrCode) var qrCode
            _ = try qrCode.generate("https://example.com")
        }

        #expect(payload.value == "https://example.com")
    }
}
#endif