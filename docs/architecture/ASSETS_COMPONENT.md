# Assets component

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `Swift/Components/Assets/` — `SystemAssetIdentifier` catalogs (T-318).

| Artifact | Role |
| --- | --- |
| `SystemAssetIdentifier.swift` | Typed asset/symbol identifiers |
| `SystemAssetIdentifier+Symbols+*.swift` | OS-version grouped SF Symbol tables |
| `SystemAssetIdentifier+Generate.swift` | Generation helpers |

## Rules

- Add new symbol tables in **version-scoped** extension files (`+Symbols+NN.swift`), not inline magic strings in SwiftUI.
- Resources / localization: package `Resources/` + SwiftGen (`ARCHITECTURE_MAP.md`).

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Assets` row