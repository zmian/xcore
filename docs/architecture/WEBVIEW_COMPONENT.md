# WebView component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/WebView/` — `WKWebView` representable (T-320).

| Artifact | Role |
| --- | --- |
| `WebView/WebView.swift` | SwiftUI wrapper, message handlers, optional new-window `WKWebView` |

## Rules

- **WebKit** import stays in this folder; do not embed `WKWebView` in arbitrary SwiftUI domains.
- Configuration uses `apply` / modifiers on `WebView` — extend this type instead of duplicating `UIViewRepresentable` bridges.
- Swizzle / WebKit startup hooks relate to [SWIZZLE_COMPONENT.md](./SWIZZLE_COMPONENT.md) (`#if canImport(WebKit)`).

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `WebView` row