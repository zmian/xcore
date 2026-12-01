# Gesture extensions (SwiftUI)

Router: [SWIFTUI_EXTENSIONS_SSOT_MESH.md](./SWIFTUI_EXTENSIONS_SSOT_MESH.md). SSOT for `SwiftUI/Extensions/Gesture/` (T-327).

| File | Role |
| --- | --- |
| `View+Gesture.swift` | Shared gesture wiring |
| `View+onTap.swift` | Tap handling helpers |
| `View+onLongPressTrackingGesture.swift` | Long-press tracking |

## Rules

- Add reusable **view gesture** modifiers here — not one-off `.onTapGesture` wrappers in apps.
- Prefer system gestures when sufficient; custom tracking belongs in this folder.

## Related

- [SWIFTUI_EXTENSIONS_INDEX.md](./SWIFTUI_EXTENSIONS_INDEX.md)