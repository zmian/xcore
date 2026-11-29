# Sheets component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/Sheets/` — fitted sheet layouts (T-320).

| Artifact | Role |
| --- | --- |
| `Sheets/FittedSheetContent.swift` | Title/message sheet with header/footer slots |
| `Sheets/CustomFittedSheetContent.swift` | Customizable fitted sheet variant |

## Rules

- Modal presentation uses SwiftUI `.sheet`; layout primitives live here — not in feature views.
- Device size class affects alignment (see `FittedSheetContent` docs); prefer `Environment(\.device)` from `Device/` when branching layout.

Popup-style windows are [POPUP_COMPONENT.md](./POPUP_COMPONENT.md), not this folder.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `Sheets` row