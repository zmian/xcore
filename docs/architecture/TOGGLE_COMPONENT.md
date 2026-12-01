# Toggle component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/Toggle/` — checkbox and loading switch styles (T-323).

| Artifact | Role |
| --- | --- |
| `ToggleStyle/ToggleStyle+Checkbox.swift` | Leading/trailing checkbox rows |
| `ToggleStyle/ToggleStyle+LoadingSwitch.swift` | Switch with in-flight state |
| `Toggle+Inits.swift` | Convenience constructors |

## Layout SSOT

`CheckboxToggleStyle` reads **`Environment(\.theme)`** for on/off colors and uses spacing tokens (`Spacer(width: .s4)`) — [THEME_COMPONENT.md](./THEME_COMPONENT.md), [SPACING_SCALE.md](./SPACING_SCALE.md). New toggle styles must not hard-code palette values.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `Toggle` row
- [BUTTON_COMPONENT.md](./BUTTON_COMPONENT.md) — shared control prominence patterns