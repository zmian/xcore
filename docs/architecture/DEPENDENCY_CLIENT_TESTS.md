# Dependency client test coverage (SSOT)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Maps each production `DependencyValues` key in [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) to behavioral tests.  
`make audit-architecture` enforces row count and on-disk test paths (`audit_dependency_client_tests.sh`).

**Total: 14** (must match dependency registry)

`appPhase` is the sole in-package `EventsClient` key — [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) (ADR 0002; not ADR 0004 composite; [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) § Event bus, **T-385**). Generic hub tests: [DEPENDENCY_SUPPLEMENTAL_TESTS.md](./DEPENDENCY_SUPPLEMENTAL_TESTS.md).

| Key | Test file | Notes |
| --- | --- | --- |
| `addressSearch` | `Tests/XcoreTests/Clients/LiveAddressSearchClientTests.swift` | Live MapKit; `#if !CI` (see `TEST_CI_POLICY.md`) |
| `appMonitoring` | `Tests/XcoreTests/Clients/AppMonitoringTests.swift` | Host-wired in package; injection-only |
| `appPhase` | `Tests/XcoreTests/Clients/AppPhaseClientTests.swift` | `EventsClient<AppPhase>` (**P-003**) |
| `appStatus` | `Tests/XcoreTests/Clients/AppStatus+SessionStateTests.swift`; `Tests/XcoreTests/Clients/AppStatusClientTests.swift` | `SessionState` rules + `changeSession` wiring |
| `audioPlayer` | `Tests/XcoreTests/Clients/AudioPlayerClientTests.swift` | Injected `play`; live in `+Live` |
| `hapticFeedback` | `Tests/XcoreTests/Clients/HapticFeedbackClientTests.swift` | |
| `imageColor` | `Tests/XcoreTests/Clients/ImageColorClientTests.swift` | Injected extract; live uses UIKit |
| `openURL` | `Tests/XcoreTests/Clients/OpenURLClientTests.swift` | |
| `pasteboard` | `Tests/XcoreTests/Clients/PasteboardClientTests.swift` | |
| `pond` | `Tests/XcoreTests/PondTests.swift` | `DependencyValues.pond` via Pond component tests |
| `pushNotifications` | `Tests/XcoreTests/Clients/PushNotificationsClientTests.swift` | UserNotifications-gated injection |
| `qrCode` | `Tests/XcoreTests/Clients/QRCodeClientTests.swift` | UIKit-gated (`#if canImport(UIKit)`) |
| `requestReview` | `Tests/XcoreTests/Clients/RequestReviewClientTests.swift` | |
| `sessionCounter` | `Tests/XcoreTests/Clients/SessionCounterPondStorageTests.swift`; `Tests/XcoreTests/DependencyKeyDefaultsTests.swift` | Storage + inert `testValue` |

Supplemental dependency tests (template, live MapKit, etc.): [DEPENDENCY_SUPPLEMENTAL_TESTS.md](./DEPENDENCY_SUPPLEMENTAL_TESTS.md).

## Adding coverage

1. Add or extend a row here when introducing a dedicated client test file.
2. Move a key off **Backlog** only when a committed test file path is listed.
3. Every key must list at least one test file (no **Exempt** or **Backlog** rows).