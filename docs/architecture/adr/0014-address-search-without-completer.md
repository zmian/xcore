# ADR 0014: Address search without `MKLocalSearchCompleter`

## Status

Proposed (**T-676**) — implementation blocked on product gate **P-005** ([ADDRESS_SEARCH_CLIENT.md](../ADDRESS_SEARCH_CLIENT.md)).

## Context

`AddressSearchClient.observe` drives `MKLocalSearchCompleter` through `LiveAddressSearchCompleterDelegate` ([`AddressSearchClient+LiveDelegate.swift`](../../../Sources/Xcore/Swift/Dependencies/AddressSearch/Client/AddressSearchClient+LiveDelegate.swift)) — the sole remaining dependency `@unchecked` site (**T-422**; push delegate removed **T-717**).

Until migration, completer rows map through ``AddressSearchResult/from(completions:)`` (**T-702**) in `LiveAddressSearchCompleterDelegate`.

Constraints:

1. **E-014** — `@MainActor` on the delegate class fails macOS CI; keep **nonisolated** delegate + `LockIsolated(MKLocalSearchCompleter)` (**T-284**).
2. **Sendable budget** — rank **1** in [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](../DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) targets deleting this delegate (**7→6** post **T-717**).
3. **UX** — completer delivers incremental suggestions; replacement must define acceptable latency/quality for `observe` sessions.

## Decision (on **P-005** closure)

1. **Remove completer-backed `observe`** — replace with async `MKLocalSearch` / `MKLocalSearchRequest` polling (or a single-shot query model) documented in [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](../ADDRESS_SEARCH_OBSERVE_MIGRATION.md) and `ADDRESS_SEARCH_CLIENT.md`; delete `LiveAddressSearchCompleterDelegate` and `AddressSearchClient+LiveDelegate.swift`.
2. **Preserve** `query`, `updateQuery`, `resolve`, `validate` contracts where possible; breaking changes require host migration notes in Example (`AddressFormReducer`).
3. **Budget** — dependency `@unchecked` **1→0**; package total **7→6** when delegate deleted.
4. **Enforcement** — update `audit_dependency_unchecked_sendable_sites.sh`, `audit_dependency_layout.sh`, `audit_unchecked_sendable_ci_holds.sh` after macOS proof; **E-014** guardrails remain.

## Consequences

- **Breaking** — autocomplete timing and suggestion sources may change; product must accept UX diff.
- **Non-goals** — does not alter **P-004** push path or sendable primitives (**E-003** / **E-004**).
- **Until P-005 closes** — keep `LiveAddressSearchCompleterDelegate`; never retry **E-014** MainActor-on-class paths. Package prep (**T-733**/`suggestionResults`, **T-734** ``fromMapItems(_:)``, **T-737** `addressSearchRequest`) is implemented but **not** wired to `observe` until the gate closes.

## Related

- [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](../DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1**
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](../UNCHECKED_SENDABLE_CI_EVIDENCE.md) **E-014**
- [adr/0010-platform-live-delegates.md](./0010-platform-live-delegates.md)