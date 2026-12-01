# `@unchecked Sendable` documentation mesh

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Single map from **live annotations (7)** to SSOT docs and audits (T-307). **Site buckets (T-439):** **1+5+1** — dependency (**T-422**) / primitives (**T-425**) / components (**T-400–T-415**). Count parity: [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) + `audit_unchecked_sendable_inventory.sh`. Dependency keys: [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md).

## By SSOT doc

| SSOT | Sites (count) | Enforcement |
| --- | --- | --- |
| [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) | Address delegate (`+LiveDelegate`) (**1**); push host routing (**T-717**); **P-005** prep **T-733**/**T-737** ([ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md)); **+LiveEngine** arc **closed T-619**; E-011 **closed T-627** | `audit_dependency_unchecked_sendable_sites.sh` (**T-422**); **T-578** per-key §; **T-597**–**T-603** / **T-611** layout; `ci_holds`; **P-003** **T-446** (**T-451**) |
| [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) | `AssociatedObjectKey`, `ReferenceBox`, `MutableReferenceBox`, `Weak`, `ValuePublisher` (5) | `audit_sendable_primitives_sites.sh` (**T-425**); E-003, E-004 in `ci_holds` |
| [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) | `Cache` class (**1**); `Value: Sendable` **T-655**; class `@unchecked` **T-658** / E-009e; delegate removed **T-660** | E-009 / E-009e; `audit_cache_call_sites.sh` (**T-400**; **T-654**); **P-002** **T-446** (**T-459**); `ci_holds` |
| [POND_STORAGE.md](./POND_STORAGE.md) | — (**0**; E-002 **T-641**; E-002b **T-643**) | `audit_pond_userdefaults_call_sites.sh` (**T-415**); `ci_holds` |
| [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) | — (**0**; E-001 **closed T-639**) | `audit_popup_transition_call_sites.sh` (**T-412**); forbid `TransitionStorage` |

**Total: 7** (live=7) — every live `@unchecked` site must appear in exactly one budget row above.

## Resolved ADR 0012 (no `@unchecked` mesh row)

| API | SSOT | Enforcement |
| --- | --- | --- |
| `AppPhase` | [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) | `ci_holds` plain `Sendable` (**T-550**) |
| Push open payload | [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) | `PushNotificationResponseSnapshot`; forbid `NotificationReceivedHandler` (**T-555**) |
| `Publisher.done(_:)` | [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md) | per-call `DoneSubscriptionLifetime`; forbid global holder (**T-633**) |
| `FormatterCodingFormatStyle` | [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md) | removed **T-635**; forbid `CodingFormatStyle+Formatter.swift` and `.formatter(…)` (**E-010**) |
| `RegexValidationPattern` | [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md) | removed **T-637**; forbid typed `regex(Regex)` (**E-005**) |
| `Popup.TransitionStorage` | [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) | removed **T-639**; `Popup.Transition` token (**E-001**) |
| `UserDefaultsPond` `@unchecked` | [POND_STORAGE.md](./POND_STORAGE.md) | removed **T-641**; `suiteName` backend (**E-002**) |
| `PondKey.Storage` `@unchecked` | [POND_STORAGE.md](./POND_STORAGE.md) | removed **T-643**; `KeychainAuthenticationPolicy` token (**E-002b**) |
| `CacheNSCacheDelegate` | [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) | removed **T-660**; `ci_holds` forbid reintroduction |

## Design spikes (call-site audits, T-400–T-415)

Component / SwiftUI budget holders have enforced call-site inventories (**T-400–T-415**). **Component spike queue (T-632):** [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md) — **E-006** **closed T-633**; **Cache** delegate removed **T-660**; plain `Sendable` reverted **T-658** (E-009e; **`Value: Sendable`** **T-655** retained); **E-002b** **closed T-643**; etc. Dependency delegates (**1** site; push removed **T-717**); product gates — [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-446**; **T-589**).

## Agent workflow

1. Before adding `@unchecked`, read [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) and [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md).
1b. Dependency delegate edits: [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md) → § `@unchecked` site (**T-422**); delegate types live in `*+LiveDelegate.swift` only (**T-597**–**T-606** closed; mesh **T-578**).
2. After a **macOS-proven** change, update inventory total, the matching SSOT doc, and evidence rows as needed.
3. Do not add a ninth mesh doc for one-off sites — extend the closest layer doc (component, dependency, extension, Pond).

## Related

- [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md) · [REGISTRY_CATALOG.md](./REGISTRY_CATALOG.md) inventories section