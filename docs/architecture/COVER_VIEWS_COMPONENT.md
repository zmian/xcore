# CoverViews component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/CoverViews/` — full-screen system covers (T-325).

| Artifact | Role |
| --- | --- |
| `SystemForceRefreshView.swift` | Blocking refresh overlay |

## Rules

- Full-screen blocking UI belongs here when reused; prefer [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) for modal alerts/toasts.
- Package-private presentation wiring may use [INTERNAL_VIEWS_COMPONENT.md](./INTERNAL_VIEWS_COMPONENT.md).

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `CoverViews` row