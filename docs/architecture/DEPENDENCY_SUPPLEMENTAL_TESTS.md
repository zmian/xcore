# Supplemental dependency-related tests

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Tests that exercise dependency clients **outside** the 14 registry rows in [DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md). Agents should run or extend these when touching the linked APIs.

| File | Scope |
| --- | --- |
| `Tests/XcoreTests/Clients/EventsClientTests.swift` | Generic `EventsClient<Event>.live` ([EVENTS_CLIENT.md](./EVENTS_CLIENT.md); ADR 0002; not ADR 0004 composite, **T-387**) |
| `Tests/XcoreTests/Clients/AppPhaseOperationTests.swift` | `AppPhaseOperation` delays ([APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md); CI timing skips) |
| `Tests/XcoreTests/Clients/LiveAddressSearchClientTests.swift` | Live MapKit engine; `suggestionResults` + shared `addressSearchRequest` **P-005** prep (**T-733** / **T-737**; `#if !CI`) |
| `Tests/XcoreTests/Clients/AddressSearchResultTests.swift` | `AddressSearchResult` contract; `fromCompletionDisplayStrings` parity with `from(completions:)` (**T-705**, **T-728**); `request()` query SSOT (**T-763**) |
| `Tests/XcoreTests/Clients/AppStatus+SessionStateTests.swift` | `AppStatus.SessionState` transitions (paired with `AppStatusClientTests`) |
| `Tests/XcoreTests/DependencyKeyDefaultsTests.swift` | Default `testValue` inertness (`sessionCounter`, etc.) |
| `Tests/XcoreTests/Clients/SessionCounterPondStorageTests.swift` | `SESSION_COUNTER_POND_STORAGE` Pond count + review ([SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md)); `@Suite(.serialized)` (**T-523**); `FeatureFlag.setValue` (**T-521**, **T-517**) |
| `Tests/XcoreTests/Clients/AppPhaseRemoteNotificationPayloadTests.swift` | ADR 0012 remote-notification JSON snapshot (**T-546**, [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md)) |
| `Tests/XcoreTests/Clients/PushNotificationResponseSnapshotTests.swift` | ADR 0012 push open snapshot (**T-555**, [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md)) |
| `Tests/XcoreTests/Clients/PushNotificationsClientTests.swift` | Push host path tests; `@Suite(.serialized)` (**T-690** / **T-695** / **T-698** / **T-700**) |
| `Tests/XcoreTests/Clients/PushNotificationCenterRoutingTests.swift` | P-004 routing SSOT (**T-673**); host migration sketch [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md) (**T-689**) |

## Enforcement

`audit_dependency_supplemental_tests.sh` verifies listed paths exist, `DEPENDENCY_CLIENT_TESTS` link, EventsClient ADR note (**T-387**), and `SessionCounterPondStorageTests` index + serialized suite on disk (**T-532**).