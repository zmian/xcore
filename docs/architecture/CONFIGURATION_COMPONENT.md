# Configuration component

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `Swift/Components/Configuration/` — `Appliable` / `XConfiguration` (T-318).

| Artifact | Role |
| --- | --- |
| `Appliable.swift` | `apply { }` and `XConfiguration` builders |
| `Configuration.swift` | Configuration container types |

## Canonical pattern

Closure-based configuration is the **default** for mutable setup (`Money.appearance()`, `AppError`, UIKit/SwiftUI call sites). Do not add one-off `configureFoo(_:)` helpers when `apply` suffices.

## Related

- [MONEY_COMPONENT.md](./MONEY_COMPONENT.md) · [APP_ERROR_COMPONENT.md](./APP_ERROR_COMPONENT.md)
- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Configuration` row