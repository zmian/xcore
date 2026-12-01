# Platform delegate Sendable spike (budget **8→7**)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Ranked levers for dropping one dependency `@unchecked` site without re-trying [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) **E-014** patterns.

**Blocked (E-014):** `@MainActor` on `LiveAddressSearchCompleterDelegate` — with or without `@unchecked` — fails macOS CI (`MKLocalSearchCompleterDelegate` conformance crosses isolation). Keep **nonisolated** delegate class + `LockIsolated(MKLocalSearchCompleter)` (**T-284**).

## Ranked levers

| Rank | Site | Lever | Budget | Risk |
| --- | --- | --- | --- | --- |
| 1 | `LivePushNotificationsCenterDelegate` | Host-owned `UNUserNotificationCenter` delegate — [adr/0013](./adr/0013-host-notification-center-delegate.md); [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md) (**T-685**); product gate **P-004** ([PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md)) | **8→7** if delegate deleted | Breaking host integration; **T-672** proposed |
| 2 | `LiveAddressSearchCompleterDelegate` | [adr/0014](./adr/0014-address-search-without-completer.md); [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md) (**T-686**); product gate **P-005** ([ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md)) | **8→7** if delegate deleted | UX/latency; **E-014**; **T-676** |
| 3 | Sendable primitives | Conditional `@unchecked` on `ReferenceBox` / `Weak` / `ValuePublisher` / `AssociatedObjectKey` | varies | **E-003** / **E-004** block plain `Sendable` |
| 4 | `Cache` class | Remove stored `NSCache` (redesign storage) | component only | **E-009e**; colocated caches **T-652** / **T-654** |

## Enforcement

- `audit_dependency_unchecked_sendable_sites.sh` — **2** sites until a rank-1/2 lever lands with macOS proof.
- `audit_unchecked_sendable_ci_holds.sh` — forbids `@MainActor` on `AddressSearchClient+LiveDelegate.swift` (**E-014**).
- New delegate `@unchecked` sites require updating [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) and this spike table.

## Related

- [adr/0010-platform-live-delegates.md](./adr/0010-platform-live-delegates.md)
- [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md)
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)