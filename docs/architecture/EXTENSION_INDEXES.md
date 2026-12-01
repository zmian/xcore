# Extension indexes (hub)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). **Grouped and root-level extensions** per layer are documented in layer-specific indexes. Folder and root file counts are enforced by `audit_*_extensions_index.sh`. SSOT meshes: [EXTENSION_SSOT_MESHES.md](./EXTENSION_SSOT_MESHES.md).

## Layer indexes

| Layer | Path | Index | Audit |
| --- | --- | --- | --- |
| Swift | `Sources/Xcore/Swift/Extensions/` | [EXTENSIONS_INDEX.md](./EXTENSIONS_INDEX.md) | `audit_extensions_index.sh` |
| SwiftUI | `Sources/Xcore/SwiftUI/Extensions/` | [SWIFTUI_EXTENSIONS_INDEX.md](./SWIFTUI_EXTENSIONS_INDEX.md) | `audit_swiftui_extensions_index.sh` |
| Cocoa | `Sources/Xcore/Cocoa/Extensions/` | [COCOA_EXTENSIONS_INDEX.md](./COCOA_EXTENSIONS_INDEX.md) | `audit_cocoa_extensions_index.sh` |

Add a folder row in the matching index when introducing a new **top-level extension group**.

## Cross-layer imports

Cocoa→SwiftUI and Swift/Components→UIKit allowlists: [LAYER_IMPORTS.md](./LAYER_IMPORTS.md) (`audit_layer_imports.sh`, ADR 0003).

Domain logic: [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md). Shared primitives: [FOUNDATION_INDEXES.md](./FOUNDATION_INDEXES.md).

## Cross-extension SSOT

| Concern | Location | Doc |
| --- | --- | --- |
| Formatter bridge (removed **T-635**) | — | [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md); use `CodingFormatStyle+StringMap.swift` / `CodingFormatStyle+Date.swift` |