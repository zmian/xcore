# InternalViews component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/InternalViews/` — package-private view glue (T-325).

| Artifact | Role |
| --- | --- |
| `ImplementationViews.swift` | Shared `internal` bodies for public styles |

## Rules

- **`internal`** view helpers that back multiple public `ButtonStyle` / `ToggleStyle` APIs live here — not in feature targets.
- Do not reference these types from app modules; they are not part of the public contract.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `InternalViews` row
- [BUTTON_COMPONENT.md](./BUTTON_COMPONENT.md)