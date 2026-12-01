# DataStatus component (Swift + SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for loadable / reloadable state split across layers (T-314).

| Layer | Path | Role |
| --- | --- | --- |
| Model | `Swift/Components/DataStatus/` | `DataStatus`, `ReloadableDataStatus`, transforms |
| Presentation | `SwiftUI/Components/DataStatusView/` | `DataStatusView`, `DataStatusList`, environment |
| Tests | `Tests/XcoreTests/DataStatus/` | Model behavior |

## Module boundary (ADR 0003)

- **Canonical state machine** lives in **Swift** (`DataStatus` is `@frozen`; conditional `Sendable` when `Success: Sendable`).
- **SwiftUI** only renders and binds environment — no duplicate idle/loading/success/failure enums in the view folder.
- Shared UI primitives at `SwiftUI/Components/` root stay presentation-only.

## Agent rule

New reload or pagination policy → extend Swift models first; views consume the public enum API. Update this doc when adding cases or cross-layer environment keys.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) · [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md)
- [APP_ERROR_COMPONENT.md](./APP_ERROR_COMPONENT.md) — failure payloads
- [ARCHITECTURE_MAP.md](./ARCHITECTURE_MAP.md) § module boundaries