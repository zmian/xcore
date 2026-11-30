# Request review client

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Canonical shape and live wiring for `RequestReviewClient` (struct client per ADR 0002).

## Public API

| Item | Value |
| --- | --- |
| Type | `struct RequestReviewClient: Sendable` |
| Dependency key | `requestReview` |
| Location | `Swift/Dependencies/RequestReview/` |
| Variants | `.live`, `.unimplemented` (folder split) |

Closure: `callAsFunction()` — StoreKit review prompt.

## Live implementation

| Piece | Role |
| --- | --- |
| `RequestReviewClient.live` | Stateless **E-013** — `Task { @MainActor in … }`; `EnvironmentValues().requestReview()` |
| `FeatureFlag.reviewPromptEnabled` | **Enable gate** checked only in `RequestReviewClient+Live.swift` |

Visit-count gating (**when** to call `requestReview()`) is **not** in `+Live`; it lives on [SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md) (`requestReviewIfNeeded` inside `incrementAndRequestReviewIfNeeded`, **T-520**). [SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md) `+Live` calls only the combined Pond API.

Pattern hub: [STATELESS_LIVE_DEPENDENCY_CLIENTS.md](./STATELESS_LIVE_DEPENDENCY_CLIENTS.md) (E-013; haptic + review).

## Enforcement

- `audit_dependency_client_shapes.sh` — this doc must reference the audit script (**T-509**).
- `audit_unchecked_sendable_ci_holds.sh` — no `LockIsolated` on `.live` (E-013).
- `audit_dependency_layout.sh` — `RequestReviewClient+Live.swift` in `RequestReview/`.
- `audit_module_placement.sh` — review visit gating on `SessionCounterPondStorage`, not `sessionCounter` `+Live` (**T-502**); supplemental gating tests (**T-517**, **T-521**); serialized `FeatureFlag` suite (**T-523**).
- `audit_dependency_per_key_live_ssot.sh` — session-counter Pond SSOT + combined API (**T-520**–**T-523**).

## Related

- `AGENTS.md` · [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (`requestReview`)
- [SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md) · [SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md)