# Button component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/Button/` — shared button styles and app chrome controls (T-322).

| Artifact | Role |
| --- | --- |
| `ButtonStyle+Prominent.swift` | Primary CTA styles; reads Theme button environment |
| `ButtonStyle+Inline.swift` / `+SeeMore` / `+ScaleEffect` | Secondary affordances |
| `ConfirmationButton`, `FilterButton`, `TimerButton`, … | Named product controls |
| `OpenMailAppButton/` | Mail deep-link (`MailApp`) |

## Layout SSOT

Button metrics (`defaultMinButtonHeight`, outline border, fonts) come from **Theme** environment — [THEME_COMPONENT.md](./THEME_COMPONENT.md). New styles must read those `@Entry` values; do not duplicate magic numbers.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `Button` row
- [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) — destructive / confirmation flows