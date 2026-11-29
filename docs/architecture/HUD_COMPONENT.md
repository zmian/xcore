# HUD component (Cocoa)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `Cocoa/Components/HUD/` — blocking overlay + hosting window (T-319).

| Artifact | Role |
| --- | --- |
| `HUD/HUD.swift` | Overlay API |
| `HUD/UIHostingWindow.swift` | SwiftUI content in UIKit window |

## Layer boundary

`UIHostingWindow.swift` is one of **four** allowed Cocoa→SwiftUI imports — [LAYER_IMPORTS.md](./LAYER_IMPORTS.md) (`audit_layer_imports.sh`). Do not add SwiftUI imports elsewhere under `Cocoa/` without updating the allowlist and ADR 0003.

## Related

- [COCOA_COMPONENT_INDEX.md](./COCOA_COMPONENT_INDEX.md) — `HUD` row
- [THEME_COMPONENT.md](./THEME_COMPONENT.md) — layout when hosting SwiftUI in HUD