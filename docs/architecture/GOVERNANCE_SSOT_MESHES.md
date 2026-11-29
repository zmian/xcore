# Governance SSOT meshes (index)

Router: [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md). Entry point for **multi-doc routing tables** agents use after placement (T-315).

| Mesh | Scope | When to read |
| --- | --- | --- |
| [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md) | 14+21+3 component folders → deep docs | New domain folder or `*_COMPONENT.md` |
| [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md) | 18 `@unchecked` → layer SSOT | Sendable / concurrency edit |
| [COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md) | Provider/fetcher dedupe | Registration list change |
| [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) | 14 `@Dependency` keys + `@unchecked` | `+Live` or handler edit |
| [SWIFTUI_EXTENSIONS_SSOT_MESH.md](./SWIFTUI_EXTENSIONS_SSOT_MESH.md) | Gesture/Size + 35 root `View+` | SwiftUI modifier / extension edit |

Placement first: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Catalog: [REGISTRY_CATALOG.md](./REGISTRY_CATALOG.md).