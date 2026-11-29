# Source layout routing (where new code goes)

Use this router before adding files under `Sources/Xcore/`. Layer map: [ARCHITECTURE_MAP.md](./ARCHITECTURE_MAP.md).

| You are adding… | Hub | Audit(s) |
| --- | --- | --- |
| Domain logic (feature area) | [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md) → layer index | `audit_*_component_index.sh` |
| Extension on stdlib / Apple types | [EXTENSION_INDEXES.md](./EXTENSION_INDEXES.md) → layer index | `audit_*_extensions_index.sh` |
| Cross-cutting helper, protocol, or `@propertyWrapper` | [FOUNDATION_INDEXES.md](./FOUNDATION_INDEXES.md) | `audit_helpers_index.sh`, etc. |
| `@Dependency` client | [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) + [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md) | `audit_dependency_layout.sh` |
| Id-dedupe provider/fetcher list | [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) | `audit_composite_registration.sh` |
| Cross-layer `import` (exception) | [LAYER_IMPORTS.md](./LAYER_IMPORTS.md) | `audit_layer_imports.sh` |
| Cocoa blocks / associated-object protocol | [COCOA_SUPPORTING_INDEX.md](./COCOA_SUPPORTING_INDEX.md) | `audit_cocoa_supporting_index.sh` |
| Product sign-off before removal / behavior change | [PRODUCT_GATES.md](./PRODUCT_GATES.md) | `audit_product_gates.sh` |

**Dependencies** live only under `Swift/Dependencies/` (see ADR 0003). **`pond`** is documented in [POND_STORAGE.md](./POND_STORAGE.md).  
Pending gates **P-002** / **P-003** link from [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) (`DatesTimers`) and [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (`appPhase`).