# SwiftUI/Components index

Hub: [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md). Domain folders under `Sources/Xcore/SwiftUI/Components/`.  
Root primitives — [SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md](./SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md) (`audit_swiftui_component_index.sh`).

**Total: 21** (`audit_swiftui_component_index.sh`).

| Folder | Responsibility |
| --- | --- |
| `Button` | Shared styles / chrome — [BUTTON_COMPONENT.md](./BUTTON_COMPONENT.md) |
| `CoverViews` | Full-screen covers — [COVER_VIEWS_COMPONENT.md](./COVER_VIEWS_COMPONENT.md) |
| `DataStatusView` | Presentation for `DataStatus` — [DATA_STATUS_COMPONENT.md](./DATA_STATUS_COMPONENT.md) |
| `Device` | Device environment — [DEVICE_COMPONENT.md](./DEVICE_COMPONENT.md) |
| `DynamicTextField` | Formatted fields — [DYNAMIC_TEXTFIELD_COMPONENT.md](./DYNAMIC_TEXTFIELD_COMPONENT.md) |
| `Environment` | Package environment keys — [ENVIRONMENT_COMPONENT.md](./ENVIRONMENT_COMPONENT.md) |
| `InternalViews` | Package-private glue — [INTERNAL_VIEWS_COMPONENT.md](./INTERNAL_VIEWS_COMPONENT.md) |
| `Label` | Settings icon styles — [LABEL_COMPONENT.md](./LABEL_COMPONENT.md) |
| `LabeledContent` | Settings rows — [LABELED_CONTENT_COMPONENT.md](./LABELED_CONTENT_COMPONENT.md) |
| `List` | Row insets / separators — [LIST_COMPONENT.md](./LIST_COMPONENT.md) |
| `PageView` | Story pager — [PAGEVIEW_COMPONENT.md](./PAGEVIEW_COMPONENT.md) |
| `Pond` | Typed storage — [POND_STORAGE.md](./POND_STORAGE.md) (`pond` dependency) |
| `Popup` | Alerts, toasts, windows — [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) |
| `ProgressViewStyle` | Line progress — [PROGRESSVIEW_STYLE_COMPONENT.md](./PROGRESSVIEW_STYLE_COMPONENT.md) |
| `Readers` | Env/geometry readers — [READERS_COMPONENT.md](./READERS_COMPONENT.md) |
| `Shapes` | Custom shapes — [SHAPES_COMPONENT.md](./SHAPES_COMPONENT.md) |
| `Sheets` | Fitted sheet content — [SHEETS_COMPONENT.md](./SHEETS_COMPONENT.md) |
| `Theme` | Layout defaults — [THEME_COMPONENT.md](./THEME_COMPONENT.md) · [SPACING_SCALE.md](./SPACING_SCALE.md) |
| `Toggle` | Checkbox / switch styles — [TOGGLE_COMPONENT.md](./TOGGLE_COMPONENT.md) |
| `ToolbarContent` | Toolbar items — [TOOLBAR_CONTENT_COMPONENT.md](./TOOLBAR_CONTENT_COMPONENT.md) |
| `WebView` | `WKWebView` wrapper — [WEBVIEW_COMPONENT.md](./WEBVIEW_COMPONENT.md) |

## Root primitives (same directory)

**Total: 12** single-file views: `BoundedView`, `CapsuleView`, `Divided`, `EmptyWidget`, `FillView`, `HideableLoadingView`, `LazyView`, `PageControl`, `Separator`, `SimplePhotoPicker`, `Spacer`, `Wrap`.

Place new **domain** UI under a folder + `*_COMPONENT.md`. Shared one-file views stay here and in the primitives doc.

Add a row before landing substantial new UI domains.