# Session counter client

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Canonical shape and live wiring for `SessionCounterClient` (struct client per ADR 0002).

## Public API

| Item | Value |
| --- | --- |
| Type | `struct SessionCounterClient: Sendable` |
| Dependency key | `sessionCounter` |
| Location | `Swift/Dependencies/SessionCounter/` |
| Variants | `.live`, `.noop`, `.unimplemented` (folder split) |

Closures: `count`, `increment`.

## Live implementation

| Type | Role |
| --- | --- |
| `LiveSessionCounterClient` | `Sendable` struct — Pond via `incrementAndRequestReviewIfNeeded` + `count` ([SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md) **T-520**); `appStatus` observation in `init` — `SessionCounterClient+LiveEngine.swift` (**T-612**) |
| `SessionCounterClient.live` | Sync **E-007** — `LockIsolated(LiveSessionCounterClient())` + `withValue` for both closures — `SessionCounterClient+Live.swift` |

Persistence rules (no `extension Pond` on `+Live`): [SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md).

Wiring: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md).

## Enforcement

- `audit_unchecked_sendable_ci_holds.sh` — E-007 holder on `.live`.
- `audit_dependency_client_shapes.sh` — this doc + `Sendable` live struct.
- `audit_dependency_layout.sh` — `+LiveEngine` required (**T-612**).
- `audit_module_placement.sh` — Pond storage placement + `incrementAndRequestReviewIfNeeded` on `+LiveEngine` (**T-520** / **T-521** / **T-523** serialized tests).
- `audit_dependency_per_key_live_ssot.sh` — index + Pond SSOT guards (**T-527**).

## Related

- `AGENTS.md` · [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (`sessionCounter`)
- [REQUEST_REVIEW_CLIENT.md](./REQUEST_REVIEW_CLIENT.md) — when visit gating calls `requestReview`
- [POND_STORAGE.md](./POND_STORAGE.md)