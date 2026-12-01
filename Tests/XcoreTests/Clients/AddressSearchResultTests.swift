//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

import Testing
import MapKit
@testable import Xcore

struct AddressSearchResultTests {
    @Test
    func equalityUsesTitleAndSubtitle() {
        let result = AddressSearchResult(title: "1 Apple Park Way", subtitle: "Cupertino, CA")
        #expect(result == AddressSearchResult(title: "1 Apple Park Way", subtitle: "Cupertino, CA"))
        #expect(result != AddressSearchResult(title: "Other", subtitle: "Cupertino, CA"))
    }

    @Test
    func fromCompletionDisplayStringsPreservesOrderAndFields() {
        let mapped = AddressSearchResult.fromCompletionDisplayStrings([
            (title: "1 Apple Park Way", subtitle: "Cupertino, CA"),
            (title: "Infinite Loop", subtitle: ""),
        ])
        #expect(mapped == [
            AddressSearchResult(title: "1 Apple Park Way", subtitle: "Cupertino, CA"),
            AddressSearchResult(title: "Infinite Loop", subtitle: ""),
        ])
    }

    @Test
    func fromCompletionDisplayStringsEmptyIsEmpty() {
        #expect(AddressSearchResult.fromCompletionDisplayStrings([]).isEmpty)
    }

    @Test
    func requestUsesCommaJoinedTitleAndSubtitle() {
        let result = AddressSearchResult(title: "1 Apple Park Way", subtitle: "Cupertino, CA")
        #expect(result.request().naturalLanguageQuery == "1 Apple Park Way, Cupertino, CA")
        #expect(result.request().resultTypes == .address)
    }
}