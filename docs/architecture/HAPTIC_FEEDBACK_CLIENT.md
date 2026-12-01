# Haptic feedback client

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Canonical shape and live wiring for `HapticFeedbackClient` (struct client per ADR 0002).

## Public API

| Item | Value |
| --- | --- |
| Type | `struct HapticFeedbackClient: Sendable` |
| Dependency key | `hapticFeedback` |
| Location | `Swift/Dependencies/HapticFeedback/` |
| Variants | `.live`, `.unimplemented` |

Closure: `callAsFunction(_ style:)` — `UIKit` feedback on `@MainActor`.

## Live implementation

| Piece | Role |
| --- | --- |
| `HapticFeedbackClient.live` | Stateless **E-013** — `Task { @MainActor in … }` ([STATELESS_LIVE_DEPENDENCY_CLIENTS.md](./STATELESS_LIVE_DEPENDENCY_CLIENTS.md)) |
| `LiveHapticFeedbackClient` | Private engines; **impact** variants must pass the requested `UIImpactFeedbackGenerator.FeedbackStyle` into `UIImpactFeedbackGenerator(style:)` (**T-498**) |

Do not wrap `.live` in `LockIsolated` (E-013). Impact wiring is regression-guarded by `audit_dependency_client_shapes.sh` (**T-511**).

Wiring: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md).

## Enforcement

- `audit_dependency_client_shapes.sh` — this doc + impact `FeedbackStyle` wiring (**T-511**).
- `audit_unchecked_sendable_ci_holds.sh` — no `LockIsolated` on `.live` (E-013).
- `audit_dependency_layout.sh` — `HapticFeedback+Live.swift` in `HapticFeedback/`.

## Related

- `AGENTS.md` · [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (`hapticFeedback`)
- [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md) — **T-498** impact style fix