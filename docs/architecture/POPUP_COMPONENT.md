# Popup component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `SwiftUI/Components/Popup/` — presentation windows, styles, and dismiss plumbing (T-300).

| Artifact | Role |
| --- | --- |
| `Popup/Popup.swift` | Namespace, `Popup.Style`, `TransitionStorage` (E-001) |
| `Popup/…` | Views, modifiers, window presentation |

## `TransitionStorage` (E-001)

`Popup.Style` is public `Sendable` but stores `AnyTransition`, which is **not `Sendable`** on macOS strict concurrency (T-088). A private `TransitionStorage` struct holds the transition and is marked `@unchecked Sendable`.

**Do not** drop the holder or mark it plain `Sendable` without macOS CI proof.

Future rename to `PopupTransitionStorage` is cosmetic only; budget reduction needs a `Sendable`-safe transition representation (e.g. tokenized transition ID) or API that does not store `AnyTransition` in a `Sendable` style.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `Popup` domain row
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-001
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)
- [CODING_DEFAULTS.md](./CODING_DEFAULTS.md) — unrelated budget; `Popup.Style` dropped `nonisolated(unsafe)` in Round 60