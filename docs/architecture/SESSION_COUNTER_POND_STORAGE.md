# Session counter Pond storage

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for persisting `sessionCounter` through `Pond` without `extension Pond` on `*+Live.swift` (ADR 0002, T-170).

| Artifact | Role |
| --- | --- |
| `SessionCounter/SessionCounterPondStorage.swift` | Canonical `sessionCount` Pond key + `count` / `increment` / `incrementAndRequestReviewIfNeeded` / `requestReviewIfNeeded(in:requestReview:)` |
| `SessionCounter/SessionCounterClient+Live.swift` | Calls `SessionCounterPondStorage`; no `extension Pond` |
| `Tests/.../SessionCounterPondStorageTests.swift` | Storage + `requestReviewIfNeeded` / `incrementAndRequestReviewIfNeeded` gating (zero, non-multiple, multiple) — registry row in [DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md); supplemental notes [DEPENDENCY_SUPPLEMENTAL_TESTS.md](./DEPENDENCY_SUPPLEMENTAL_TESTS.md) (**T-507**, **T-517**, **T-521**) |

## Rules for new Pond-backed clients

1. Add a dedicated `*PondStorage.swift` (or similarly named helper) in the client folder.
2. Keep Pond key strings and read/write logic there — not in `+Live` via `extension Pond`.
3. Session-count-driven App Store review gating lives on `SessionCounterPondStorage.requestReviewIfNeeded`, not in `+Live`. Live unlock/increment paths call `incrementAndRequestReviewIfNeeded` only (**T-520**).
4. Enforced by `audit_module_placement.sh`.

## Tests

Gating tests must configure `FeatureFlag.reviewPromptVisitMultipleOf` via `FeatureFlag.setValue` (see [DEPENDENCY_SUPPLEMENTAL_TESTS.md](./DEPENDENCY_SUPPLEMENTAL_TESTS.md) **T-507**). Suite uses `@Suite(.serialized)` — [TEST_CI_POLICY.md](./TEST_CI_POLICY.md) (**T-523**). Cover skip when count is zero, not a multiple, and fire on exact multiple (**T-517**). Enforced by `audit_module_placement.sh`.

## Related

- [REQUEST_REVIEW_CLIENT.md](./REQUEST_REVIEW_CLIENT.md) — live enable gate vs visit gating here
- [SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md) — live engine + E-007 wiring
- [POND_STORAGE.md](./POND_STORAGE.md) — `pond` dependency + placement rules
- [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md) — `SessionCounter/` row
- [adr/0002-dependency-client-template.md](./adr/0002-dependency-client-template.md)