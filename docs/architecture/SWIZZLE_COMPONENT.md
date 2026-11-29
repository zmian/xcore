# Swizzle component (Cocoa)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `Cocoa/Components/Swizzle/` — opt-in method swizzling at launch (T-319).

| Artifact | Role |
| --- | --- |
| `Swizzle/SwizzleManager.swift` | `@MainActor` `start(options:additionalSelectors:)` entry |
| `Swizzle/Swizzle.swift` | Low-level swizzle helpers |

## Rules

- Call **`SwizzleManager.start`** once from app `init` (see in-file ExampleApp snippet). No lazy swizzle from random feature code.
- Block-based UIKit targets use associated objects under `Cocoa/Blocks/` — keys must be `AssociatedObjectKey` ([COCOA_SUPPORTING_INDEX.md](./COCOA_SUPPORTING_INDEX.md), ADR 0006).
- WebKit-related swizzles are guarded with `#if canImport(WebKit)` in `SwizzleManager`.

## Related

- [COCOA_COMPONENT_INDEX.md](./COCOA_COMPONENT_INDEX.md) — `Swizzle` row
- [adr/0003-module-boundaries.md](./adr/0003-module-boundaries.md)