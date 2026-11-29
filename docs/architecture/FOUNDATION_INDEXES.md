# Foundation primitives (hub)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). **Flat Swift foundation** folders — helpers, protocols, and property wrappers — are not domain components or extensions. Counts are enforced by `audit_*_index.sh` scripts.

## Indexes

| Area | Path | Index | Audit |
| --- | --- | --- | --- |
| Helpers | `Sources/Xcore/Swift/Helpers/` | [HELPERS_INDEX.md](./HELPERS_INDEX.md) | `audit_helpers_index.sh` |
| Protocols | `Sources/Xcore/Swift/Protocols/` | [SWIFT_PROTOCOLS_INDEX.md](./SWIFT_PROTOCOLS_INDEX.md) | `audit_swift_protocols_index.sh` |
| Property wrappers | `Sources/Xcore/Swift/PropertyWrappers/` | [SWIFT_PROPERTY_WRAPPERS_INDEX.md](./SWIFT_PROPERTY_WRAPPERS_INDEX.md) | `audit_swift_property_wrappers_index.sh` |

## Neighbor SSOT

| Concern | Hub |
| --- | --- |
| Domain components (per layer) | [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md) |
| Extensions (per layer) | [EXTENSION_INDEXES.md](./EXTENSION_INDEXES.md) |
| Layout spacing (`Constants.swift`) | [SPACING_SCALE.md](./SPACING_SCALE.md) |
| `@unchecked` conditional primitives | [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) — site inventory **T-425** (`audit_sendable_primitives_sites.sh`; E-003, E-004) |
| Fatal errors / debug traps | [FATAL_ERROR_HELPERS.md](./FATAL_ERROR_HELPERS.md) (T-333) |

Add a row in the matching index before merging new **shared primitive** files (not new domains).