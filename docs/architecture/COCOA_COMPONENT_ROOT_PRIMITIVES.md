# Cocoa component root primitives

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for **single-file** types at `Cocoa/Components/*.swift` (T-331).

| File | Role |
| --- | --- |
| `AnimationRunLoop` | Run-loop linked animations |
| `PassthroughView` | Hit-testing passthrough `UIView` |
| `SpacerView` | Fixed layout spacer |
| `UIAccessibility+ReturnFocus` | Accessibility focus return |
| `UIAnimator` | Animation helper |
| `WKWeakDelegate` | Weak WebKit delegate holder |
| `XCView` | Base view utilities |

## Rules

- UIKit helpers that are not HUD / Swizzle / UIImage domains stay here — promote to a folder when multiple related files appear.
- HUD overlays: [HUD_COMPONENT.md](./HUD_COMPONENT.md); hosting window pattern, not duplicate window code in apps.

## Related

- [COCOA_COMPONENT_INDEX.md](./COCOA_COMPONENT_INDEX.md)