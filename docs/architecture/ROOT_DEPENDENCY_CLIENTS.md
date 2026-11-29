# Root dependency clients (inline `live`)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for the **four** production clients defined as single files under `Sources/Xcore/Swift/Dependencies/` (not subfolders). Enforced by `ROOT_INLINE_LIVE` in `audit_dependency_layout.sh` and [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md).

| File | Key | Notes |
| --- | --- | --- |
| `ImageColorClient.swift` | `imageColor` | Async SwiftUI color extract |
| `OpenURLClient.swift` | `openURL` | UIKit / watchOS open URL |
| `PasteboardClient.swift` | `pasteboard` | UIPasteboard bridge |
| `QRCodeClient.swift` | `qrCode` | UIKit + CoreImage (`#if canImport(UIKit)`) |

## Canonical live variant name

Root clients follow ADR 0002: the production variant is **`static var live`**, not domain-specific aliases.

| Client | Change (T-176) |
| --- | --- |
| `OpenURLClient` | Removed `static var system` → use **`.live`** (breaking for downstream code still referencing `.system`) |

Do not reintroduce `system` (or other) aliases without updating this doc, `DEPENDENCY_LAYOUT.md`, and `ROOT_INLINE_LIVE`.

## Splitting into `+Live`

Moving a root client into a subfolder with `*+Live.swift` requires decrementing the root-client total (4), updating [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) live wiring, and extending `audit_dependency_layout.sh`.

## Tests

Per-key injection tests: [DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md).