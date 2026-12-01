# UIFont extensions (Cocoa)

Router: [COCOA_EXTENSIONS_SSOT_MESH.md](./COCOA_EXTENSIONS_SSOT_MESH.md). SSOT for `Cocoa/Extensions/UIFont/` (T-328).

| File | Role |
| --- | --- |
| `UIFont+App.swift` | App-specific font accessors |
| `UIFont+Typeface.swift` | Design-system typeface |
| `UIFont+Registration.swift` | Runtime font registration |
| `UIFont+Extensions.swift` | Shared helpers |

## Rules

- Custom fonts register through **`UIFont+Registration`** — not duplicate `CTFontManagerRegisterFontsForURL` in apps.
- SwiftUI font bridges use [SWIFTUI_VIEW_EXTENSIONS_ROUTING.md](./SWIFTUI_VIEW_EXTENSIONS_ROUTING.md) (`Font+Extensions`).

## Related

- [COCOA_EXTENSIONS_INDEX.md](./COCOA_EXTENSIONS_INDEX.md)