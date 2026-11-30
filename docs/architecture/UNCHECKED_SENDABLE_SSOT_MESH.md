# `@unchecked Sendable` documentation mesh

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Single map from **live annotations (16)** to SSOT docs and audits (T-307). **Site buckets (T-439):** **3+5+8** — dependency (**T-422**) / primitives (**T-425**) / components (**T-400–T-415**). Count parity: [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) + `audit_unchecked_sendable_inventory.sh`. Dependency keys: [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md).

## By SSOT doc

| SSOT | Sites (count) | Enforcement |
| --- | --- | --- |
| [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) | Push delegate, address delegate, `LiveAudioClient` (3) | `audit_dependency_unchecked_sendable_sites.sh` (**T-422**); **T-578** per-key § `@unchecked` site on [ADDRESS_SEARCH_CLIENT](./ADDRESS_SEARCH_CLIENT.md), [AUDIO_PLAYER_CLIENT](./AUDIO_PLAYER_CLIENT.md), [PUSH_NOTIFICATIONS_CLIENT](./PUSH_NOTIFICATIONS_CLIENT.md) via [DEPENDENCY_PER_KEY_LIVE_SSOT](./DEPENDENCY_PER_KEY_LIVE_SSOT.md); `ci_holds`; **P-003** **T-446** (**T-451**) |
| [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) | `AssociatedObjectKey`, `ReferenceBox`, `MutableReferenceBox`, `Weak`, `ValuePublisher` (5) | `audit_sendable_primitives_sites.sh` (**T-425**); E-003, E-004 in `ci_holds` |
| [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) | `Cache`, `CacheNSCacheDelegate` (2) | E-009; `audit_cache_call_sites.sh` (**T-400**); **P-002** **T-446** (**T-459**) |
| [POND_STORAGE.md](./POND_STORAGE.md) | `UserDefaultsPond`, `PondKey.Storage` (2) | E-002 `audit_pond_userdefaults_call_sites.sh` (**T-415**); T-305 `ci_holds` |
| [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md) | `DoneSubscriberCancellables` (1) | E-006; `audit_combine_done_call_sites.sh` (**T-408**) |
| [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md) | `RegexValidationPattern` (1) | E-005; `audit_validation_regex_call_sites.sh` (**T-402**) |
| [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) | `TransitionStorage` (1) | E-001; `audit_popup_transition_call_sites.sh` (**T-412**) |
| [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md) | `FormatterCodingFormatStyle` (1) | E-010; `audit_formatter_coding_call_sites.sh` (**T-404**) |

**Total: 16** — every site must appear in exactly one row above.

## Resolved ADR 0012 (no `@unchecked` mesh row)

| API | SSOT | Enforcement |
| --- | --- | --- |
| `AppPhase` | [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) | `ci_holds` plain `Sendable` (**T-550**) |
| Push open payload | [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) | `PushNotificationResponseSnapshot`; forbid `NotificationReceivedHandler` (**T-555**) |

## Design spikes (call-site audits, T-400–T-415)

Component / SwiftUI budget holders through **Pond** and **Popup** have enforced production call-site inventories. Next levers: [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) and product gates (**P-002**, **P-003**) — [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-446**; mesh **T-587–T-589**) · [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md).

## Agent workflow

1. Before adding `@unchecked`, read [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) and [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md).
1b. Dependency delegate edits: open the per-key doc from [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md) → § `@unchecked` site (**T-422**, mesh **T-578**).
2. After a **macOS-proven** change, update inventory total, the matching SSOT doc, and evidence rows as needed.
3. Do not add a ninth mesh doc for one-off sites — extend the closest layer doc (component, dependency, extension, Pond).

## Related

- [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md) · [REGISTRY_CATALOG.md](./REGISTRY_CATALOG.md) inventories section
- [adr/0007-unchecked-sendable-inventory.md](./adr/0007-unchecked-sendable-inventory.md) · [adr/0009-unchecked-sendable-ci-holds.md](./adr/0009-unchecked-sendable-ci-holds.md)