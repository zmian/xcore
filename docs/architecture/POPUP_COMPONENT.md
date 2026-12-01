# Popup component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `SwiftUI/Components/Popup/` — presentation windows, styles, and dismiss plumbing (T-300). Package `@unchecked` budget **7** (**T-439** **1+5+1**); **0** of **3** component sites — **E-001 closed T-639**.

| Artifact | Role |
| --- | --- |
| `Popup/Popup.swift` | Namespace, `Popup.Style`, `Popup.Transition` (Sendable token) |
| `Popup/…` | Views, modifiers, window presentation |

## `Popup.Transition` (E-001 closed **T-639**)

`Popup.Style` is public `Sendable`. Transitions are stored as `Popup.Transition` (`scaleOpacity`, `moveOpacity`) and materialized via `anyTransition` at presentation time. **`TransitionStorage`** and `AnyTransition` stored properties were removed (**12→11**).

**Breaking:** `Popup.Style.init` takes `Popup.Transition` instead of `AnyTransition`. Built-in `.alert` and `.toast` are unchanged at call sites.

macOS green **`ab22bd76`** ([run 46562412760](https://github.com/zmian/xcore/actions/runs/46562412760)) — **T-640**; canonical green in `GOVERNANCE_SUMMARY.md`. `Popup.Style` hashes `alignment` / `ignoresSafeAreaEdges` via `String(reflecting:)` (Xcode 26).

**Do not** reintroduce `TransitionStorage` or store `AnyTransition` in `Popup.Style` (`audit_unchecked_sendable_ci_holds.sh`).

## Call-site inventory (T-412 / **T-639**)

`audit_popup_transition_call_sites.sh` requires `Popup.Transition` and at least one `.anyTransition` use under `Popup/`.

| Site | Count | Notes |
| --- | --- | --- |
| `View+Popup.swift` | **1** | `.transition(style.transition.anyTransition)` |

Package-wide reduction budget **7→6** — [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1** (**P-005**).

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `Popup` domain row
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-001 historical failure; closed **T-639**
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)
- [CODING_DEFAULTS.md](./CODING_DEFAULTS.md) — unrelated budget; `Popup.Style` dropped `nonisolated(unsafe)` in Round 60