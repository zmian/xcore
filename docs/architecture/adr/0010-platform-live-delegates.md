# ADR 0010: Platform `+Live` delegates

## Status

Accepted (PR #153, T-285–T-286).

## Context

UIKit and MapKit require `NSObject` subclasses for several delegates. Dependency `+Live` engines were made `Sendable` where possible (T-256, T-276), leaving `@unchecked Sendable` on small delegate types. Nested `Delegate` classes inside engines obscured ownership and complicated agent refactors.

## Decision

1. **Split:** Live **engines** are `Sendable` classes/structs in `*+Live.swift`; platform **delegates** are `final class Live…Delegate: NSObject, …, @unchecked Sendable` in a sibling `*+LiveDelegate.swift` (**T-597**, **T-598**). Module visibility (not `fileprivate`) when the engine wires the delegate from `+Live`.
2. **Names:** `LivePushNotificationsCenterDelegate`, `LiveAddressSearchCompleterDelegate` (no nested `Delegate`). Internal component `NSObject` delegates follow the same rule (e.g. `CacheNSCacheDelegate`, T-294).
3. **SSOT:** [DEPENDENCY_LIVE_WIRING.md](../DEPENDENCY_LIVE_WIRING.md) § Platform delegates; per-key [PUSH_NOTIFICATIONS_CLIENT.md](../PUSH_NOTIFICATIONS_CLIENT.md), [ADDRESS_SEARCH_CLIENT.md](../ADDRESS_SEARCH_CLIENT.md).
4. **Enforcement:** `audit_dependency_layout.sh` (required `+LiveDelegate` paths; no delegate types in `+Live.swift`, **T-603**); `audit_unchecked_sendable_ci_holds.sh` (T-276, T-284, T-286).

## Consequences

- `@unchecked Sendable` budget unchanged (delegate site moves off engine; not removed).
- New platform delegates must follow naming + `+LiveDelegate` file layout before macOS CI proof (**T-601**).
- Related: ADR 0007 reduction queue; ADR 0009 CI holds for async `.live` (E-012).