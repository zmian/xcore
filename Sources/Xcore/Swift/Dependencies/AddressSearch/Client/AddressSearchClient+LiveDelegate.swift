//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation
internal import MapKit

// MARK: - Completer delegate

/// `@MainActor` MapKit completer bridge; `@unchecked` retained (**E-014**; **T-667** drops inner `LockIsolated`).
@MainActor
final class LiveAddressSearchCompleterDelegate: NSObject, MKLocalSearchCompleterDelegate, @unchecked Sendable {
    private let completer = MKLocalSearchCompleter()
    private let onResults: @Sendable ([AddressSearchResult]) -> Void

    init(onResults: @escaping @Sendable ([AddressSearchResult]) -> Void) {
        self.onResults = onResults
        super.init()
        completer.delegate = self
        completer.resultTypes = .address
    }

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        onResults(completer.results.map(AddressSearchResult.init))
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        onResults([])
    }

    var query: String {
        get { completer.queryFragment }
        set { completer.queryFragment = newValue }
    }

    deinit {
        completer.cancel()
    }
}