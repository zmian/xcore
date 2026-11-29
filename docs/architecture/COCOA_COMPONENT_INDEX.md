# Cocoa layer index

Hub: [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md). Authoritative map of **domain folders** under `Sources/Xcore/Cocoa/Components/`.  
Sibling areas (`Blocks/`, `Extensions/`, `Protocols/`) are documented below but not included in **Total**.

**Total: 3** domain folders (`audit_cocoa_component_index.sh`).

| Folder | Responsibility |
| --- | --- |
| `HUD` | Overlay + hosting window — [HUD_COMPONENT.md](./HUD_COMPONENT.md) |
| `Swizzle` | Launch-time swizzling — [SWIZZLE_COMPONENT.md](./SWIZZLE_COMPONENT.md) |
| `UIImage` | Fetcher/transform composites — [UIImage_COMPONENT.md](./UIImage_COMPONENT.md) |

## Root primitives (`Components/`)

**Total: 7** — [COCOA_COMPONENT_ROOT_PRIMITIVES.md](./COCOA_COMPONENT_ROOT_PRIMITIVES.md): `AnimationRunLoop`, `PassthroughView`, `SpacerView`, `UIAccessibility+ReturnFocus`, `UIAnimator`, `WKWeakDelegate`, `XCView`.

## Sibling areas

| Area | Role |
| --- | --- |
| Blocks | Block-based targets — [COCOA_SUPPORTING_INDEX.md](./COCOA_SUPPORTING_INDEX.md) |
| Extensions | UIKit / AVFoundation extensions — [COCOA_EXTENSIONS_INDEX.md](./COCOA_EXTENSIONS_INDEX.md) |
| Protocols | Associated-object pattern — [COCOA_SUPPORTING_INDEX.md](./COCOA_SUPPORTING_INDEX.md) |

Place new **image / HUD / swizzle** domains under `Components/`; add a table row before merging substantial features.