# SwiftUI component root primitives

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for **single-file** views at `SwiftUI/Components/*.swift` (not domain folders; T-326).

| File | Role |
| --- | --- |
| `BoundedView` | Clips content to bounds |
| `CapsuleView` | Capsule-shaped container |
| `Divided` | Divided layout helper |
| `EmptyWidget` | Placeholder widget chrome |
| `FillView` | Expands to available space |
| `HideableLoadingView` | Loading visibility toggle |
| `LazyView` | Defers `body` construction |
| `PageControl` | UIKit page control bridge |
| `Separator` | Themed separator line — use before ad-hoc `Divider` styling |
| `SimplePhotoPicker` | Photo picker wrapper |
| `Spacer` | Fixed-width spacer view |
| `Wrap` | Flow / wrap layout |

## Rules

- Reusable **view primitives** that are not a full domain stay here — once a primitive gains styles, environment keys, or multiple files, promote it to a folder + `*_COMPONENT.md`.
- Layout spacing for separators and stacks should use Theme tokens — [THEME_COMPONENT.md](./THEME_COMPONENT.md).
- Loading chrome defers to [DATA_STATUS_COMPONENT.md](./DATA_STATUS_COMPONENT.md) for status-mode presentation.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — root file list
- [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md)