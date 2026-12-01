# Stateless `+Live` dependency clients

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for production keys whose `.live` has **no engine struct/class** — only `@MainActor` work inside the closure (E-013).

| Key | File | Pattern |
| --- | --- | --- |
| `hapticFeedback` | `HapticFeedback/HapticFeedback+Live.swift` | `Task { @MainActor in … }`; static `LiveHapticFeedbackClient` engines — [HAPTIC_FEEDBACK_CLIENT.md](./HAPTIC_FEEDBACK_CLIENT.md) |
| `requestReview` | `RequestReview/RequestReviewClient+Live.swift` | `Task { @MainActor in … }`; `EnvironmentValues().requestReview()` — per-key gates: [REQUEST_REVIEW_CLIENT.md](./REQUEST_REVIEW_CLIENT.md) |

## Rules

- Do **not** wrap `.live` in `LockIsolated` (E-013; distinct from E-007 sync engines).
- Enforced: `audit_unchecked_sendable_ci_holds.sh` (forbid `LockIsolated` in these `+Live` files).

## Related

- [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) · [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) (E-013)
- Sync/async live engines: [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md), [SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md), [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md), [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md)