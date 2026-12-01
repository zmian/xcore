# Component domain SSOT mesh

Router: [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md). Maps **domain folders** to deep SSOT docs (T-313). Not every domain needs a `*_COMPONENT.md` on day one; concurrency, composite, or product gates trigger one.

## Swift (`Swift/Components/`) — 14 domains

| Folder | SSOT | Trigger |
| --- | --- | --- |
| `Analytics` | [ANALYTICS_COMPONENT.md](./ANALYTICS_COMPONENT.md) | Composite hub (init dedupe T-349) |
| `AppError` | [APP_ERROR_COMPONENT.md](./APP_ERROR_COMPONENT.md) | Error hub (T-317) |
| `Assets` | [ASSETS_COMPONENT.md](./ASSETS_COMPONENT.md) | Symbol tables (T-318) |
| `Cache` | [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) | E-009 / delegate |
| `Combine` | [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md) | E-006 |
| `Concurrency` | [CONCURRENCY_COMPONENT.md](./CONCURRENCY_COMPONENT.md) | Async streams (T-318) |
| `Configuration` | [CONFIGURATION_COMPONENT.md](./CONFIGURATION_COMPONENT.md) | `Appliable` (T-318) |
| `DataStatus` | [DATA_STATUS_COMPONENT.md](./DATA_STATUS_COMPONENT.md) | Cross-layer Swift + SwiftUI (T-314) |
| `DatesTimers` | [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) (P-002) | Product gate |
| `Encoding` | [ENCODING_COMPONENT.md](./ENCODING_COMPONENT.md) | Hex/crypto (T-318) |
| `FeatureFlag` | [FEATURE_FLAG_COMPONENT.md](./FEATURE_FLAG_COMPONENT.md) | Composite ([COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md); **T-349–T-354**) |
| `Money` | [MONEY_COMPONENT.md](./MONEY_COMPONENT.md) | Appearance + [FORMATTING_DEFAULTS.md](./FORMATTING_DEFAULTS.md) (T-316) |
| `Transformer` | [TRANSFORMER_COMPONENT.md](./TRANSFORMER_COMPONENT.md) | Sync/async transforms (T-318) |
| `Validation` | [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md) | E-005 |

Root primitives: [SWIFT_COMPONENT_ROOT_PRIMITIVES.md](./SWIFT_COMPONENT_ROOT_PRIMITIVES.md); sendable subset — [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md).

## SwiftUI (`SwiftUI/Components/`) — 21 domains

| Folder | SSOT | Notes |
| --- | --- | --- |
| `Pond` | [POND_STORAGE.md](./POND_STORAGE.md) | Dependency placement; **E-002** / **E-002b** **closed T-641** / **T-643** |
| `Popup` | [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) | E-001 **closed T-639** |
| `Theme` | [THEME_COMPONENT.md](./THEME_COMPONENT.md) | [SPACING_SCALE.md](./SPACING_SCALE.md) |
| `DataStatusView` | [DATA_STATUS_COMPONENT.md](./DATA_STATUS_COMPONENT.md) | Presentation half of T-314 |
| `Environment` | [ENVIRONMENT_COMPONENT.md](./ENVIRONMENT_COMPONENT.md) | Package `@Entry` keys (T-320) |
| `Sheets` | [SHEETS_COMPONENT.md](./SHEETS_COMPONENT.md) | Fitted sheets (T-320) |
| `WebView` | [WEBVIEW_COMPONENT.md](./WEBVIEW_COMPONENT.md) | WebKit bridge (T-320) |
| `Device` | [DEVICE_COMPONENT.md](./DEVICE_COMPONENT.md) | `Environment(\.device)` (T-321) |
| `List` | [LIST_COMPONENT.md](./LIST_COMPONENT.md) | Row insets / Theme SSOT (T-321) |
| `Button` | [BUTTON_COMPONENT.md](./BUTTON_COMPONENT.md) | Theme-driven styles (T-322) |
| `PageView` | [PAGEVIEW_COMPONENT.md](./PAGEVIEW_COMPONENT.md) | Story pager env keys (T-322) |
| `Label` | [LABEL_COMPONENT.md](./LABEL_COMPONENT.md) | Settings icon label (T-323) |
| `Toggle` | [TOGGLE_COMPONENT.md](./TOGGLE_COMPONENT.md) | Theme-colored toggles (T-323) |
| `Readers` | [READERS_COMPONENT.md](./READERS_COMPONENT.md) | `EnvironmentReader` (T-323) |
| `DynamicTextField` | [DYNAMIC_TEXTFIELD_COMPONENT.md](./DYNAMIC_TEXTFIELD_COMPONENT.md) | Config + formatter SSOT (T-324) |
| `LabeledContent` | [LABELED_CONTENT_COMPONENT.md](./LABELED_CONTENT_COMPONENT.md) | Settings rows (T-324) |
| `ProgressViewStyle` | [PROGRESSVIEW_STYLE_COMPONENT.md](./PROGRESSVIEW_STYLE_COMPONENT.md) | Line progress (T-324) |
| `CoverViews` | [COVER_VIEWS_COMPONENT.md](./COVER_VIEWS_COMPONENT.md) | System covers (T-325) |
| `InternalViews` | [INTERNAL_VIEWS_COMPONENT.md](./INTERNAL_VIEWS_COMPONENT.md) | Style implementation glue (T-325) |
| `Shapes` | [SHAPES_COMPONENT.md](./SHAPES_COMPONENT.md) | Custom shapes (T-325) |
| `ToolbarContent` | [TOOLBAR_CONTENT_COMPONENT.md](./TOOLBAR_CONTENT_COMPONENT.md) | Shared toolbar (T-325) |

**Deep docs: 21/21** — full SwiftUI component SSOT (minimum enforced in `audit_swiftui_component_index.sh`, T-325).  
Root single-file views: [SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md](./SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md) (T-326).

## Cocoa (`Cocoa/Components/`) — 3 domains

| Folder | SSOT | Notes |
| --- | --- | --- |
| `UIImage` | [UIImage_COMPONENT.md](./UIImage_COMPONENT.md) | Composite fetcher/transform |
| `HUD` | [HUD_COMPONENT.md](./HUD_COMPONENT.md) | Layer import allowlist (T-319) |
| `Swizzle` | [SWIZZLE_COMPONENT.md](./SWIZZLE_COMPONENT.md) | Launch `SwizzleManager` (T-319) |

Root primitives: [COCOA_COMPONENT_ROOT_PRIMITIVES.md](./COCOA_COMPONENT_ROOT_PRIMITIVES.md) (T-331).

## Related meshes

| Concern | Mesh |
| --- | --- |
| `@unchecked Sendable` (9) | [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md) |
| Id dedupe composites | [COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md) |
| `@Dependency` live / Sendable | [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) |

## Agent rule

Substantial new behavior in an **index-only** domain → add a row to the matching layer index, then add `*_COMPONENT.md` (or cross-domain SSOT) **in the same PR** if the change introduces inventory budget, composite registration, product gate, or CI hold.