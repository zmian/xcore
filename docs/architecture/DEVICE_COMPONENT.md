# Device component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/Device/` — `Environment(\.device)` and screen metadata (T-321).

| Artifact | Role |
| --- | --- |
| `Device/Device.swift` | `Device.current`, `UserInterfaceIdiom`, OS info; `@Entry` environment |

## Rules

- Use **`Device.current`** or `Environment(\.device)` for layout branching — not raw `UIDevice`/`horizontalSizeClass` scattered in feature views.
- Screen rotation subscription uses `LockIsolated<AnyCancellable?>` on iOS; type is `Sendable` + `ObservableObject`.
- Domain-specific environment keys stay in domain folders — package-wide keys in [ENVIRONMENT_COMPONENT.md](./ENVIRONMENT_COMPONENT.md).

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `Device` row
- [SHEETS_COMPONENT.md](./SHEETS_COMPONENT.md) — size-class sheet alignment