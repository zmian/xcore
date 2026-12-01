# Money component

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `Swift/Components/Money/` — amount model, formatting, SwiftUI styles (T-316).

| Artifact | Role |
| --- | --- |
| `Money.swift` | Core `Money` type; `Appearance` proxy (`LockIsolated` state) |
| `Money+Format.swift` | Format styles; fraction digits use [FORMATTING_DEFAULTS.md](./FORMATTING_DEFAULTS.md) |
| `Money+Style.swift` / `Money+View.swift` | SwiftUI presentation (import SwiftUI) |
| `Tests/...` | Format and appearance behavior |

## Global appearance (canonical)

`Money.appearance()` is a **single shared `Appearance`** (`Sendable` + `LockIsolated<State>`), not `UIAppearance` / associated objects (see type docs). Configure at launch via `apply { … }`.

Do not add parallel global money styling outside this API.

## Formatting defaults

`defaultFractionDigits` / `maxFractionDigits` are frozen SSOT — `audit_formatting_defaults.sh`. Call sites pass explicit digits when product needs differ.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Money` row
- [FORMATTING_DEFAULTS.md](./FORMATTING_DEFAULTS.md) · [adr/0005-metadata-and-theme-globals.md](./adr/0005-metadata-and-theme-globals.md)