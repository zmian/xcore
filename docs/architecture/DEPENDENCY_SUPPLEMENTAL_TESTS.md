# Supplemental dependency-related tests

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Tests that exercise dependency clients **outside** the 14 registry rows in [DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md). Agents should run or extend these when touching the linked APIs.

| File | Scope |
| --- | --- |
| `Tests/XcoreTests/Clients/EventsClientTests.swift` | Generic `EventsClient<Event>.live` ([EVENTS_CLIENT.md](./EVENTS_CLIENT.md); ADR 0002; not ADR 0004 composite, **T-387**) |
| `Tests/XcoreTests/Clients/AppPhaseOperationTests.swift` | `AppPhaseOperation` delays ([APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md); CI timing skips) |
| `Tests/XcoreTests/Clients/LiveAddressSearchClientTests.swift` | Live MapKit engine (`#if !CI`) |
| `Tests/XcoreTests/Clients/AppStatus+SessionStateTests.swift` | `AppStatus.SessionState` transitions (paired with `AppStatusClientTests`) |
| `Tests/XcoreTests/DependencyKeyDefaultsTests.swift` | Default `testValue` inertness (`sessionCounter`, etc.) |
| `Tests/XcoreTests/Clients/SessionCounterPondStorageTests.swift` | Pond count + review gating (zero, non-multiple, multiple, combined increment API); use `FeatureFlag.setValue` for `reviewPromptVisitMultipleOf` (**T-507**, **T-517**, **T-521**) |

## Enforcement

`audit_dependency_supplemental_tests.sh` verifies listed paths exist and this doc references `DEPENDENCY_CLIENT_TESTS.md`.