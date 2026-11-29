# Label component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/Label/` — settings and list icon labels (T-323).

| Artifact | Role |
| --- | --- |
| `LabelStyle+SettingsIcon.swift` | Tinted rounded icon for settings rows |
| `LabelStyle+IconPlacementEdge.swift` | Leading/trailing icon placement |

## Rules

- Prefer **dot-syntax** `LabelStyle` factories (`.settingsIcon(tint:)`) for discoverability — match Button/PageView style extensions.
- Icon metrics (28pt tile, `.small` image scale) are canonical for settings-style rows; align row height with [THEME_COMPONENT.md](./THEME_COMPONENT.md) when embedded in forms.
- For title + value chrome, use `LabeledContent` (see index) instead of duplicating `Label` layouts.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `Label` row
- [LIST_COMPONENT.md](./LIST_COMPONENT.md) — list row spacing