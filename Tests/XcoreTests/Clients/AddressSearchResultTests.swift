//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

import Testing
@testable import Xcore

struct AddressSearchResultTests {
    @Test
    func equalityUsesTitleAndSubtitle() {
        let result = AddressSearchResult(title: "1 Apple Park Way", subtitle: "Cupertino, CA")
        #expect(result == AddressSearchResult(title: "1 Apple Park Way", subtitle: "Cupertino, CA"))
        #expect(result != AddressSearchResult(title: "Other", subtitle: "Cupertino, CA"))
    }
}