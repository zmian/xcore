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

Call sites use unlabeled closure invocation (e.g. `observe(sessionID)`, `updateQuery(text, sessionID)`), not the former protocol argument labels `observe(id:)` / `updateQuery(_:id:)`.

## Live implementation

| Type | Role |
| --- | --- |
| `LiveAddressSearchClient` | `Sendable` MapKit/Contacts engine wired by `AddressSearchClient.live` (public for `supportedRegions` tests) |
| `LiveAddressSearchCompleterDelegate` | `@MainActor` + `@unchecked` `NSObject` + `MKLocalSearchCompleterDelegate` (**T-667**; inner `LockIsolated` removed post **E-014**) |

Wiring: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) (async direct capture, **E-012**).

## Breaking change (P-001, resolved)

The public `protocol AddressSearchClient` and `NoopAddressSearchClient` / `UnimplementedAddressSearchClient` types were removed. Host apps that conformed to the protocol must switch to `AddressSearchClient` struct variants or dependency overrides.

## `@unchecked` site (**T-422**)

| Symbol | File | Inventory |
| --- | --- | --- |
| `LiveAddressSearchCompleterDelegate` | `AddressSearchClient+LiveDelegate.swift` | [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) § Site inventory |

Budgeted by `audit_dependency_unchecked_sendable_sites.sh` (**2** dependency `@unchecked` sites — delegates only; **T-627**). Do not add `@unchecked` here without updating that hub.

## Enforcement

- `audit_dependency_unchecked_sendable_sites.sh` — `LiveAddressSearchCompleterDelegate` listed (**T-422**).
- `audit_unchecked_sendable_ci_holds.sh` — `LiveAddressSearchClient: Sendable`; `LiveAddressSearchCompleterDelegate` (T-284); no nested `Delegate` (T-285).
- `audit_dependency_client_shapes.sh` — zero protocol clients; struct `AddressSearchClient` (engine/delegate: `ci_holds`).
- `audit_dependency_layout.sh` — only `AddressSearch/Client/` may nest client sources; `live` in `AddressSearchClient+Live.swift`; delegate in `AddressSearchClient+LiveDelegate.swift` (**T-597**).
- `audit_product_gates.sh` — resolved **P-001** row in `PRODUCT_GATES.md` links this doc.
- `TEST_CI_POLICY.md` + `audit_ci_test_policy.sh` — `LiveAddressSearchClientTests` compile-excluded on CI.

## Related

- [ADR 0002](./adr/0002-dependency-client-template.md)
- [TEST_CI_POLICY.md](./TEST_CI_POLICY.md) — live geocoder tests excluded on CI