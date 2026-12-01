# Readers component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/Readers/` — environment and geometry readers (T-323).

| Artifact | Role |
| --- | --- |
| `EnvironmentReader.swift` | Passes an environment value into a `@ViewBuilder` closure |
| `AxisGeometryReader.swift` | Axis-scoped geometry for layout measurement |

## Rules

- Use **`EnvironmentReader`** when a child needs a typed environment value without proliferating `@Environment` properties on intermediate views — keeps dependency edges visible at the call site.
- Do not add one-off “reader” views in feature modules; extend this folder when the pattern is reusable.
- Package-wide keys remain documented in [ENVIRONMENT_COMPONENT.md](./ENVIRONMENT_COMPONENT.md); readers are utilities, not key SSOT.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `Readers` row
- [THEME_COMPONENT.md](./THEME_COMPONENT.md) — common `\.theme` reader use case