# `@unchecked Sendable` documentation mesh

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Single map from **live annotations (18)** to SSOT docs and audits (T-307). Count parity: [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) + `audit_unchecked_sendable_inventory.sh`. Dependency keys: [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md).

## By SSOT doc

| SSOT | Sites (count) | Enforcement |
| --- | --- | --- |
| [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) | Push handler, delegates, `AppPhase`, `LiveAudioClient` (5) | `ci_holds`, per-key `*_CLIENT.md` |
| [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) | `AssociatedObjectKey`, `ReferenceBox`, `MutableReferenceBox`, `Weak`, `ValuePublisher` (5) | E-003, E-004 in `ci_holds` |
| [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) | `Cache`, `CacheNSCacheDelegate` (2) | E-009 delegate; inventory |
| [POND_STORAGE.md](./POND_STORAGE.md) | `UserDefaultsPond`, `PondKey.Storage` (2) | E-002, T-305 in `ci_holds` |
| [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md) | `DoneSubscriberCancellables` (1) | E-006 |
| [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md) | `RegexValidationPattern` (1) | E-005 |
| [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) | `TransitionStorage` (1) | E-001 |
| [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md) | `FormatterCodingFormatStyle` (1) | E-010 |

**Total: 18** — every site must appear in exactly one row above.

## Agent workflow

1. Before adding `@unchecked`, read [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) and [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md).
2. After a **macOS-proven** change, update inventory total, the matching SSOT doc, and evidence rows as needed.
3. Do not add a ninth mesh doc for one-off sites — extend the closest layer doc (component, dependency, extension, Pond).

## Related

- [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md) · [REGISTRY_CATALOG.md](./REGISTRY_CATALOG.md) inventories section
- [adr/0007-unchecked-sendable-inventory.md](./adr/0007-unchecked-sendable-inventory.md) · [adr/0009-unchecked-sendable-ci-holds.md](./adr/0009-unchecked-sendable-ci-holds.md)