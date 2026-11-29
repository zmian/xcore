# ProgressViewStyle component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/ProgressViewStyle/` — shared progress indicators (T-324).

| Artifact | Role |
| --- | --- |
| `LineProgressViewStyle.swift` | Horizontal line progress |

## Rules

- Add new **`ProgressViewStyle`** types here when reused across features; one-off progress UI can stay local until a second caller exists.
- Tint and track colors should flow from `Environment(\.theme)` — [THEME_COMPONENT.md](./THEME_COMPONENT.md).

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `ProgressViewStyle` row