//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import Foundation
internal import MapKit

// MARK: - Completer sessions (MainActor)

@MainActor
enum AddressSearchCompleterSessions {
    static var delegates: [UUID: LiveAddressSearchCompleterDelegate] = [:]

    static func install(id: UUID, onResults: @escaping @Sendable ([AddressSearchResult]) -> Void) {
        delegates[id] = LiveAddressSearchCompleterDelegate(onResults: onResults)
    }

    static func remove(id: UUID) {
        delegates[id] = nil
    }

    static func updateQuery(_ query: String, id: UUID) {
        delegates[id]?.query = query
    }
}

extension AddressSearchCompleterSessions {
    nonisolated static func installFromIsolation(id: UUID, onResults: @escaping @Sendable ([AddressSearchResult]) -> Void) {
        Task { @MainActor in
            install(id: id, onResults: onResults)
        }
    }

    nonisolated static func removeFromIsolation(id: UUID) {
        Task { @MainActor in
            remove(id: id)
        }
    }

    nonisolated static func updateQueryFromIsolation(_ query: String, id: UUID) {
        Task { @MainActor in
            updateQuery(query, id: id)
        }
    }
}

// MARK: - Completer delegate

/// MapKit completer delegate; MainActor-only (**T-664**).
@MainActor
final class LiveAddressSearchCompleterDelegate: NSObject, MKLocalSearchCompleterDelegate {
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