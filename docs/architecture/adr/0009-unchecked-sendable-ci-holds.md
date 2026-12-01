# ADR 0009: `@unchecked Sendable` macOS CI holds

## Status

Accepted (PR #153).

## Context

ADR 0007 allows removing `@unchecked` when types can be made properly `Sendable` or bridged via `LockIsolated`. On GitHub Actions `build-test-lint`, several reduction attempts **failed** while local Linux `make audit-architecture` still passed. Re-applying them wastes CI cycles and destabilizes parallel agent work.

## Decision

1. **Evidence SSOT:** `UNCHECKED_SENDABLE_CI_EVIDENCE.md` records each failed or forbidden pattern (E-001–E-013) with task IDs and failing type messages.
2. **Enforcement:** `audit_unchecked_sendable_ci_holds.sh` asserts canonical code for E-003–E-013 (holders, banned `LockIsolated` bridges, required sync `.live` holders, stateless lives), platform delegate layout (ADR 0010), and ADR **0012** payload SSOT (`AppPhase` plain `Sendable` **T-550**; `PushNotificationResponseSnapshot` + no `NotificationReceivedHandler` **T-555**). Dependency `.live` patterns: [DEPENDENCY_LIVE_WIRING.md](../DEPENDENCY_LIVE_WIRING.md).
3. **Agent rule:** Do not delete `RegexValidationPattern`, `DoneSubscriberCancellables`, or downgrade listed `@unchecked` sites; do not re-apply E-009–E-011 `LockIsolated` bridges, E-012 async holders, or E-013 stateless holders without a **new** lever and green macOS CI proof (new evidence row). **E-011:** exploration gate **T-622** **closed T-627** (`LiveAudioClient` plain `Sendable` + `@MainActor` session) — do not re-open T-254; see [AUDIO_PLAYER_CLIENT.md](../AUDIO_PLAYER_CLIENT.md).

## Consequences

- Part of `make audit-architecture` (44 scripts).
- `UNCHECKED_SENDABLE_ROADMAP.md` links CI holds; reduction queue defers to evidence for listed sites.
- Preference order in ADR 0007 still applies; this ADR documents **proven** exceptions to naive application of (a)–(c).
- Platform delegate layout (engine vs `NSObject` delegate): [0010-platform-live-delegates.md](./0010-platform-live-delegates.md).
- Product gates **P-002** / **P-003** may block budget reductions beyond CI holds — [PRODUCT_GATES.md](../PRODUCT_GATES.md) (**T-446**; doc mesh **T-587–T-589**).