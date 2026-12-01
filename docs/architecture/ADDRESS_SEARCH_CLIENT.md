# Address search client

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Single source of truth for `AddressSearchClient` (canonical struct client per ADR 0002).

## Public API

| Item | Value |
| --- | --- |
| Type | `struct AddressSearchClient: Sendable` |
| Dependency key | `addressSearch` |
| Location | `Swift/Dependencies/AddressSearch/Client/` — **sole** nested `Client/` package ([DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md), T-187) |
| Variants | `.live`, `.noop`, `.unimplemented` |

Closure fields: `query`, `updateQuery`, `resolve`, `validate`, `observe`.

Result mapping: ``AddressSearchResult/from(completions:)`` — completer → `[AddressSearchResult]` SSOT (**T-702**; **T-728** `fromCompletionDisplayStrings`; **T-734** ``fromMapItems(_:)`` for `MKLocalSearch`); **P-005** observe migration.

Call sites use unlabeled closure invocation (e.g. `observe(sessionID)`, `updateQuery(text, sessionID)`), not the former protocol argument labels `observe(id:)` / `updateQuery(_:id:)`.

## Live implementation

| Type | Role |
| --- | --- |
| `LiveAddressSearchClient` | `Sendable` MapKit/Contacts engine wired by `AddressSearchClient.live` (public for `supportedRegions` tests); `addressSearchRequest` SSOT (**T-737**); `suggestionResults(matching:)` (**T-733** **P-005** prep; `observe` still completer-backed) |
| `LiveAddressSearchCompleterDelegate` | `@unchecked` `NSObject` + `MKLocalSearchCompleterDelegate` for `observe` sessions |

Wiring: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) (async direct capture, **E-012**).

## Breaking change (P-001, resolved)

The public `protocol AddressSearchClient` and `NoopAddressSearchClient` / `UnimplementedAddressSearchClient` types were removed. Host apps that conformed to the protocol must switch to `AddressSearchClient` struct variants or dependency overrides.

## `@unchecked` site (**T-422**)

| Symbol | File | Inventory |
| --- | --- | --- |
| `LiveAddressSearchCompleterDelegate` | `AddressSearchClient+LiveDelegate.swift` | [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) § Site inventory |

Budgeted by `audit_dependency_unchecked_sendable_sites.sh` (**1** dependency `@unchecked` site — delegate only; **T-717** / **T-627**). Do not add `@unchecked` here without updating that hub.

## Enforcement

- `audit_dependency_unchecked_sendable_sites.sh` — `LiveAddressSearchCompleterDelegate` listed (**T-422**).
- `audit_unchecked_sendable_ci_holds.sh` — `LiveAddressSearchClient: Sendable`; `LiveAddressSearchCompleterDelegate` (T-284); no nested `Delegate` (T-285).
- `audit_dependency_client_shapes.sh` — zero protocol clients; struct `AddressSearchClient` (engine/delegate: `ci_holds`).
- `audit_dependency_layout.sh` — only `AddressSearch/Client/` may nest client sources; `live` in `AddressSearchClient+Live.swift`; delegate in `AddressSearchClient+LiveDelegate.swift` (**T-597**).
- `audit_product_gates.sh` — resolved **P-001** row in `PRODUCT_GATES.md` links this doc.
- `TEST_CI_POLICY.md` + `audit_ci_test_policy.sh` — `LiveAddressSearchClientTests` compile-excluded on CI.
- `DEPENDENCY_SUPPLEMENTAL_TESTS.md` + `audit_dependency_supplemental_tests.sh` — `AddressSearchResultTests` `request()` SSOT (**T-763**).

## Product gate (P-005)

Dropping `LiveAddressSearchCompleterDelegate` requires removing or replacing completer-backed `observe` sessions. Proposed migration: [adr/0014-address-search-without-completer.md](./adr/0014-address-search-without-completer.md) and [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md); ranked lever: [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1** (**7→6**). **Do not** apply **E-014** `@MainActor` on the delegate class.

Closure requires product confirmation that async `MKLocalSearch` (or revised `observe` contract) is acceptable for autocomplete UX in Example / downstream apps.

## Sendable coupling (P-005)

While **P-005** is open, `LiveAddressSearchCompleterDelegate` stays in the **1** dependency `@unchecked` budget (**T-422**). Index: [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-676**).

## Enforcement (P-005)

`audit_product_gates.sh` — **P-005** row links this doc; enforces `AddressFormReducer` `observe` / `updateQuery` baseline (**T-716**). Until closure: `audit_dependency_unchecked_sendable_sites.sh`, `audit_unchecked_sendable_ci_holds.sh`, `audit_dependency_layout.sh` (delegate file required).

## Related

- [ADR 0002](./adr/0002-dependency-client-template.md)
- [adr/0014-address-search-without-completer.md](./adr/0014-address-search-without-completer.md) (**P-005**)
- [TEST_CI_POLICY.md](./TEST_CI_POLICY.md) — live geocoder tests excluded on CI