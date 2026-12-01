# Swift/Helpers index

Hub: [FOUNDATION_INDEXES.md](./FOUNDATION_INDEXES.md). Flat **cross-cutting primitives** under `Sources/Xcore/Swift/Helpers/` (not domain logic — [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md)).

**Total: 9** files (`audit_helpers_index.sh`).

| File | Role |
| --- | --- |
| `Xcore.swift` | Module entry: `@_exported` AnyCodable, KeychainAccess, Dependencies |
| `Constants.swift` | AppConstants; spacing forwards — [SPACING_SCALE.md](./SPACING_SCALE.md) |
| `AppInfo.swift` | Bundle / version helpers for host apps |
| `Functions.swift` | Small shared top-level utilities |
| `Memoize.swift` | Memoization helper |
| `Meta.swift` | Reflection / metadata utilities |
| `Mirror+OpenExistential.swift` | Mirror ergonomics |
| `FatalReason.swift` | Debuggable precondition messages — [FATAL_ERROR_HELPERS.md](./FATAL_ERROR_HELPERS.md) |
| `Samples.swift` | Preview / sample data helpers |

Prefer `Swift/Components/` for new domain code; only add helpers used across layers.