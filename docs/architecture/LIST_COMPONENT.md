# List component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/List/` — row insets, separators, row styles (T-321).

| Artifact | Role |
| --- | --- |
| `List+RowInsets.swift` | `customListRowInsets` environment; defaults via `EdgeInsets.listRow` |
| `List+Separator.swift` | `listRowSeparatorStyle` |
| `List+RowStyle.swift` | Row style modifiers |

## Layout SSOT

Row insets default through **`EdgeInsets.listRow`** → `Theme` spacing ([THEME_COMPONENT.md](./THEME_COMPONENT.md), `audit_layout_ssot.sh`). Do not hard-code list insets in app screens.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `List` row
- [ENVIRONMENT_COMPONENT.md](./ENVIRONMENT_COMPONENT.md) — domain-local `@Entry` pattern