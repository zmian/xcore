# DynamicTextField component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/DynamicTextField/` — formatted text fields (T-324).

| Layer | Role |
| --- | --- |
| `Configuration/` | `TextFieldConfiguration` presets (address, phone, SSN, date, …) |
| `Formatter/` | `TextFieldFormatter` — masking, decimal, phone |
| `TextField/` | `DynamicTextField`, styles (default, line, prominent) |

## Rules

- New field types add a **`TextFieldConfiguration`** preset + formatter in this tree — not ad-hoc `TextField` + `onChange` in apps.
- Output formatting for persistence belongs in Swift formatters ([FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md)) when crossing encoding boundaries.
- Styles read Theme typography/colors where applicable — [THEME_COMPONENT.md](./THEME_COMPONENT.md).

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `DynamicTextField` row
- [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md) — input validation SSOT (Swift)