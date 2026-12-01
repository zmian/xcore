# Popup component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `SwiftUI/Components/Popup/` — presentation windows, styles, and dismiss plumbing (T-300). Package `@unchecked` budget **14** (**T-439** **2+5+7**); **1** of **7** component sites (**T-412**).

| Artifact | Role |
| --- | --- |
| `Popup/Popup.swift` | Namespace, `Popup.Style`, `TransitionStorage` (E-001) |
| `Popup/…` | Views, modifiers, window presentation |

## `TransitionStorage` (E-001)

`Popup.Style` is public `Sendable` but stores `AnyTransition`, which is **not `Sendable`** on macOS strict concurrency (T-088). A private `TransitionStorage` struct holds the transition and is marked `@unchecked Sendable`.

**Do not** drop the holder or mark it plain `Sendable` without macOS CI proof.

Future rename to `PopupTransitionStorage` is cosmetic only; budget reduction needs a `Sendable`-safe transition representation (e.g. tokenized transition ID) or API that does not store `AnyTransition` in a `Sendable` style.

## Call-site inventory (T-412 / E-001 spike)

`audit_popup_transition_call_sites.sh` budgets **1** `TransitionStorage(` construction in `Popup.swift` (`Popup.Style` init). No external production wiring.

| Site | Count | Notes |
| --- | --- | --- |
| `Popup.swift` (`Popup.Style`) | **1** | Private holder; `ci_holds` E-001 |

### Reduction options

1. **Tokenized transition** — `Popup.Style` stores a `Sendable` enum ID; resolve `AnyTransition` on main actor at presentation time.
2. **Non-Sendable style** — breaking: drop `Sendable` from public `Popup.Style` where transitions are customized.
3. **Keep holder** — budget unchanged until macOS CI proves a redesign.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `Popup` domain row
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-001
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)
- [CODING_DEFAULTS.md](./CODING_DEFAULTS.md) — unrelated budget; `Popup.Style` dropped `nonisolated(unsafe)` in Round 60