# Environment keys (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for package-wide `EnvironmentValues` in `SwiftUI/Components/Environment/` (T-320).

| Artifact | Role |
| --- | --- |
| `Environment/EnvironmentValues.swift` | `theme`, button font/height, outline border color |

## Placement rules

| Scope | Where to add keys |
| --- | --- |
| Package-wide defaults | `Environment/EnvironmentValues.swift` (this folder) |
| Domain-specific | Same domain folder (e.g. `Popup+Environment.swift`, `List+RowInsets.swift`) |
| Device / safe area | `Device/`, `SwiftUI/Extensions/` — document in domain or extension index |

Use `@Entry` (SwiftUI) for new keys. **`theme`** ties to [THEME_COMPONENT.md](./THEME_COMPONENT.md) / [SPACING_SCALE.md](./SPACING_SCALE.md).

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `Environment` row
- [THEME_COMPONENT.md](./THEME_COMPONENT.md)