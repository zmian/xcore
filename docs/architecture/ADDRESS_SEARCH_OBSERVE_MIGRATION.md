# Address search `observe` migration (P-005)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for removing `LiveAddressSearchCompleterDelegate` per [adr/0014-address-search-without-completer.md](./adr/0014-address-search-without-completer.md). Product gate **P-005** must close before deleting `AddressSearchClient+LiveDelegate.swift`.

## Current coupling (package)

| Piece | Role |
| --- | --- |
| `observe(id:)` | `AsyncStream` backed by per-id `LiveAddressSearchCompleterDelegate` |
| `updateQuery(_:id:)` | Mutates completer query for that session |
| `LockIsolated(MKLocalSearchCompleter)` | **E-014** — delegate stays **nonisolated**; no `@MainActor` on delegate class |

Example (`AddressFormReducer`) calls `observe(state.id)` on appear, `updateQuery` on search binding changes, and cancels on disappear.

## Package live contract (today)

| API | Behavior |
| --- | --- |
| `observe(id:)` | Registers `LiveAddressSearchCompleterDelegate` in per-id `delegates` map; yields `AddressSearchResult.from(completions:)` (**T-702**; row mapper `fromCompletionDisplayStrings` **T-728**) |
| `updateQuery(_:id:)` | Updates completer query for that session id |
| Termination | Clears delegate entry for id |

## Target shape (post **P-005**)

Replace completer sessions with debounced async `MKLocalSearch` (same engine as `query` / `resolve`):

1. `updateQuery` stores the latest query string per `UUID` and schedules a debounced search task.
2. `observe` yields `[AddressSearchResult]` from that task (MapKit suggestion quality may differ from completer).
3. Remove `delegates` dictionary and `+LiveDelegate.swift`; package budget **7→6** (last dependency `@unchecked` site).

```swift
// Sketch — inside LiveAddressSearchClient after P-005
public func observe(id: UUID) -> AsyncStream<[AddressSearchResult]> {
    AsyncStream { continuation in
        sessions.withValue { $0[id] = ObserveSession(continuation: continuation) }
        continuation.onTermination { [weak self] _ in
            self?.sessions.withValue { $0[id] = nil }
        }
    }
}

public func updateQuery(_ query: String, id: UUID) {
    sessions.withValue { session in
        session[id]?.scheduleSearch(query) { results in
            session[id]?.continuation.yield(results)
        }
    }
}
```

`scheduleSearch` should call `LiveAddressSearchClient.searchResponse(for:)` / `suggestionResults(matching:)` (**T-733**; `addressSearchRequest` **T-737**; shared error mapping with `query` / `resolve`), with debounce aligned to Example UX (product picks interval during **P-005**). Row mapping uses ``AddressSearchResult/fromMapItems(_:)`` (**T-734**) / `fromCompletionDisplayStrings` (**T-728**).

## Closure checklist (**P-005**)

1. Product accepts autocomplete UX without `MKLocalSearchCompleter`.
2. Example `AddressFormReducer` behavior preserved (appear observe, binding `updateQuery`, cancel on disappear).
3. Delete `LiveAddressSearchCompleterDelegate`; update `audit_dependency_unchecked_sendable_sites.sh`, layout audits, **E-014** evidence rows.

## Enforcement (pre-closure)

- [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) § **P-005**
- `audit_product_gates.sh` — **P-005** row; Example `AddressFormReducer` observe contract (**T-716**)
- `audit_unchecked_sendable_ci_holds.sh` — forbids **E-014** on delegate file

## Related

- [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1** (**7→6**)
- [PRODUCT_GATES.md](./PRODUCT_GATES.md)