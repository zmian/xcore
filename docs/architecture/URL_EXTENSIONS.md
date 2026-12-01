# URL extensions (Swift)

Router: [SWIFT_EXTENSIONS_SSOT_MESH.md](./SWIFT_EXTENSIONS_SSOT_MESH.md). SSOT for `Swift/Extensions/URL/` (T-329).

| File | Role |
| --- | --- |
| `URL+Extensions.swift` | General URL helpers |
| `URL+ResolvingRedirectedLink.swift` | Redirect resolution |
| `URL+SecurityScopedResource.swift` | Security-scoped bookmarks |
| `URL+SensitiveQueryItems.swift` | Redact/log-safe query handling |

## Rules

- Logging or analytics URLs must strip sensitive query items via **`URL+SensitiveQueryItems`** — not manual string replaces.
- WebKit loads: [WEBVIEW_COMPONENT.md](./WEBVIEW_COMPONENT.md).

## Related

- [EXTENSIONS_INDEX.md](./EXTENSIONS_INDEX.md)