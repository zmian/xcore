# Component root primitives (hub)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Single-file types under each layer’s `Components/` directory (not domain folders). Counts enforced in `audit_*_component_index.sh` (T-332).

| Layer | Count | SSOT | Index |
| --- | --- | --- | --- |
| Swift | 18 | [SWIFT_COMPONENT_ROOT_PRIMITIVES.md](./SWIFT_COMPONENT_ROOT_PRIMITIVES.md) | [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) |
| SwiftUI | 12 | [SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md](./SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md) | [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) |
| Cocoa | 7 | [COCOA_COMPONENT_ROOT_PRIMITIVES.md](./COCOA_COMPONENT_ROOT_PRIMITIVES.md) | [COCOA_COMPONENT_INDEX.md](./COCOA_COMPONENT_INDEX.md) |

**Total: 37** across layers ([GOVERNANCE_METRICS.md](./GOVERNANCE_METRICS.md)).

## Rules

- New **reusable** one-file component types belong here until promoted to a domain folder + `*_COMPONENT.md`.
- Sendable conditional primitives on Swift roots — [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) (`ReferenceBox`, `Weak`; `ValuePublisher` in `Combine/`).
- Domain map: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md).