# ToolbarContent component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/ToolbarContent/` — shared toolbar items (T-325).

| Artifact | Role |
| --- | --- |
| `DismissToolbarItem.swift` | Standard dismiss control |

## Rules

- Reusable **`ToolbarContent`** builders live here; one-off toolbar buttons stay in features until duplicated.
- Dismiss behavior should align with navigation patterns documented in app shells — no alternate dismiss SSOT in Xcore.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `ToolbarContent` row