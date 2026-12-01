//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation
internal import MapKit

// MARK: - Completer delegate

final class LiveAddressSearchCompleterDelegate: NSObject, MKLocalSearchCompleterDelegate, @unchecked Sendable {
    private let searchCompleter = LockIsolated(MKLocalSearchCompleter())
    private let onResults: @Sendable ([AddressSearchResult]) -> Void

    init(onResults: @escaping @Sendable ([AddressSearchResult]) -> Void) {
        self.onResults = onResults
        super.init()
        searchCompleter.withValue { completer in
            completer.delegate = self
            completer.resultTypes = .address
        }
    }

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        onResults(AddressSearchResult.from(completions: completer.results))
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        onResults([])
    }

    var query: String {
        get { searchCompleter.withValue { $0.queryFragment } }
        set {
            searchCompleter.withValue { $0.queryFragment = newValue }
        }
    }

    deinit {
        searchCompleter.withValue { $0.cancel() }
    }
}