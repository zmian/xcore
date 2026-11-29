# Shapes component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/Shapes/` — reusable shapes and trim helpers (T-325).

| Artifact | Role |
| --- | --- |
| `Arc.swift`, `Triangle.swift`, `Parallelogram.swift` | Custom `Shape` types |
| `Shape+Trim.swift`, `Shape+UnevenRoundedRectangle.swift` | Shape utilities |

## Rules

- Add **reusable** `Shape` types here; prefer SwiftUI built-ins when sufficient.
- Shape layout should remain independent of Theme unless fill/stroke is applied at call site.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `Shapes` row