# Component domain indexes (hub)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). **Domain folders** under each layer’s `Components/` tree are listed in layer-specific indexes. Counts and table rows are enforced by `audit_*_component_index.sh`.

## Layer indexes

| Layer | Path | Index | Audit |
| --- | --- | --- | --- |
| Swift | `Sources/Xcore/Swift/Components/` | [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) | `audit_component_index.sh` |
| SwiftUI | `Sources/Xcore/SwiftUI/Components/` | [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) | `audit_swiftui_component_index.sh` |
| Cocoa | `Sources/Xcore/Cocoa/Components/` | [COCOA_COMPONENT_INDEX.md](./COCOA_COMPONENT_INDEX.md) | `audit_cocoa_component_index.sh` |

Add a table row in the matching index **before** merging substantial new domains. Domain → deep doc map: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md) (T-313). Root `Components/*.swift` files: [COMPONENT_ROOT_PRIMITIVES_INDEX.md](./COMPONENT_ROOT_PRIMITIVES_INDEX.md) (T-332).

## Cross-domain SSOT (not separate indexes)

| Concern | Domains | Doc |
| --- | --- | --- |
| Id dedupe registration | `FeatureFlag`, `UIImage` fetcher, `Analytics` | [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) · [COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md) (**T-349–T-354**; `audit_composite_registration.sh`) |
| Typed storage (`pond`) | SwiftUI `Pond` | [POND_STORAGE.md](./POND_STORAGE.md) (E-002; T-302) |
| Layout / Theme domain | SwiftUI `Theme`; forwards from `Constants.swift` | [THEME_COMPONENT.md](./THEME_COMPONENT.md) · [SPACING_SCALE.md](./SPACING_SCALE.md) (T-308) |
| Legacy date formatting | Swift `DatesTimers` | [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) (P-002) |
| NSCache wrapper + delegate | Swift `Cache` | [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) (T-297) |
| Regex validation holder | Swift `Validation` | [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md) (T-298) |
| `Publisher.done` cancellables | Swift `Combine` | [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md) (T-299) |
| Popup transition holder | SwiftUI `Popup` | [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) (T-300) |
| WebKit bridge | SwiftUI `WebView` | [WEBVIEW_COMPONENT.md](./WEBVIEW_COMPONENT.md) (T-320) |

**Foundation** primitives — [FOUNDATION_INDEXES.md](./FOUNDATION_INDEXES.md).  
**Extensions** per layer — [EXTENSION_INDEXES.md](./EXTENSION_INDEXES.md).

Cocoa HUD / Swizzle: [HUD_COMPONENT.md](./HUD_COMPONENT.md) · [SWIZZLE_COMPONENT.md](./SWIZZLE_COMPONENT.md) (T-319).