# Production `DependencyValues` registry

Authoritative list of dependency keys shipped in the **Xcore** package (app-defined clients are out of scope).  
Placement: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md) · folder rules [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md).  
`make audit-architecture` verifies this count matches `DependencyKey` enums in `Sources/Xcore`.

**Total: 14**

| Key | Type | Location |
| --- | --- | --- |
| `addressSearch` | `AddressSearchClient` | `Swift/Dependencies/AddressSearch/` |
| `appMonitoring` | `AppMonitoring` | `Swift/Dependencies/AppMonitoring/` |
| `appPhase` | `AppPhaseClient` (`EventsClient<AppPhase>`) | `Swift/Dependencies/AppPhase/` |
| `appStatus` | `AppStatusClient` | `Swift/Dependencies/AppStatus/` |
| `audioPlayer` | `AudioPlayerClient` | `Swift/Dependencies/AudioPlayerClient/` |
| `hapticFeedback` | `HapticFeedbackClient` | `Swift/Dependencies/HapticFeedback/` |
| `imageColor` | `ImageColorClient` | `Swift/Dependencies/` |
| `openURL` | `OpenURLClient` | `Swift/Dependencies/` |
| `pasteboard` | `PasteboardClient` | `Swift/Dependencies/` |
| `pond` | `Pond` | `SwiftUI/Components/Pond/` (allowlisted placement) |
| `pushNotifications` | `PushNotificationsClient` | `Swift/Dependencies/PushNotificationsClient/` |
| `qrCode` | `QRCodeClient` | `Swift/Dependencies/` |
| `requestReview` | `RequestReviewClient` | `Swift/Dependencies/RequestReview/` |
| `sessionCounter` | `SessionCounterClient` | `Swift/Dependencies/SessionCounter/` (`SessionCounterPondStorage` for Pond key) |

## Test coverage

Per-key behavioral tests: [DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md) (`audit_dependency_client_tests.sh`).

## Layout sub-SSOT

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md) § Dependency layout sub-SSOT. Per-key `+Live` index: [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md) (**T-513**).

| Pattern | Doc |
| --- | --- |
| Folder `+Live` / `+LiveEngine` / `+LiveDelegate` / root inline / host-wired | [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md) (**T-597**–**T-604**; **T-611**–**T-612**) |
| Address search struct client (`Client/` nest) | [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) (P-001) |
| Push notifications live split | [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) (T-276) |
| Audio player live holder | [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md) (T-280) |
| `EventsClient` template | [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) |
| Four root inline `live` files | [ROOT_DEPENDENCY_CLIENTS.md](./ROOT_DEPENDENCY_CLIENTS.md) |
| Host `liveValue: .unimplemented` | [HOST_WIRED_DEPENDENCY_CLIENTS.md](./HOST_WIRED_DEPENDENCY_CLIENTS.md) |
| `+Noop` / `+Unimplemented` file split | [VARIANT_SPLIT_CLIENTS.md](./VARIANT_SPLIT_CLIENTS.md) |
| Legacy `*Client` folder suffix (2) | [LEGACY_DEPENDENCY_FOLDER_SUFFIX.md](./LEGACY_DEPENDENCY_FOLDER_SUFFIX.md) |
| Supplemental tests (non-registry) | [DEPENDENCY_SUPPLEMENTAL_TESTS.md](./DEPENDENCY_SUPPLEMENTAL_TESTS.md) |
| `+Live` sync vs async wiring | [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) |
| Sendable erasure on live keys | [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) — **1** site **T-422** (**T-717** / **T-627**; `audit_dependency_unchecked_sendable_sites.sh`); per-key § via [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md) (**T-578**–**T-581** mesh closed) |
| Stateless `+Live` (pattern hub) | [STATELESS_LIVE_DEPENDENCY_CLIENTS.md](./STATELESS_LIVE_DEPENDENCY_CLIENTS.md) (E-013) |
| Haptic feedback live engines | [HAPTIC_FEEDBACK_CLIENT.md](./HAPTIC_FEEDBACK_CLIENT.md) (**T-498** impact styles, **T-511**) |
| Request review live + visit gating split | [REQUEST_REVIEW_CLIENT.md](./REQUEST_REVIEW_CLIENT.md) · [SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md) (**T-506**) |
| Session counter live + Pond storage | [SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md) · [SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md) |
| `pond` dependency (SwiftUI placement) | [POND_STORAGE.md](./POND_STORAGE.md) |

## Patterns

- **Struct clients:** all production keys use closure struct shape (ADR 0002), including `addressSearch`.
- **Typealias client:** `appPhase` over `EventsClient` ([EVENTS_CLIENT.md](./EVENTS_CLIENT.md), ADR 0002).
- **Template:** `EventsClient<Event>` — host apps register their own keys (documented in source).

## Composite registration (components, not DI keys)

Production registry keys are **not** ADR 0004 composite provider lists (`uniqued(\.id)` on init/`add`). Lifecycle hub `appPhase` is an **event bus** over `EventsClient` — contrast [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) § Event bus (not a composite). Component-side dedupe policy: [COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md) (**T-349–T-354**; `audit_composite_registration.sh`).

## Live wiring

Folder vs root placement and where `live` is defined: [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md) (`audit_dependency_layout.sh`).  
Implementation patterns (sync `LockIsolated` holder vs async direct capture): [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md).

| Key | Package `liveValue` | Layout category |
| --- | --- | --- |
| `appMonitoring` | `.unimplemented` | Host-wired (app registers analytics) |
| `appStatus` | `.unimplemented` | Host-wired (app registers session/status) |
| `appPhase` | `.live` | `EventsClient<AppPhase>` (see P-003 below) |
| `addressSearch` | `.live` | Nested `Client/` + `*+Live.swift` + `*+LiveDelegate.swift` (**T-597**; observe **T-702**; mappers **T-728** / **T-734**; **P-005** prep **T-733** / `addressSearchRequest` **T-737**) |
| `audioPlayer`, `sessionCounter` | `.live` | `*+Live.swift` + `*+LiveEngine.swift` (E-007; **T-611**–**T-612**) |
| `hapticFeedback`, `requestReview` | `.live` | Subfolder `*+Live.swift` (or `HapticFeedback+Live.swift`; E-013) |
| `pushNotifications` | `.live` | Subfolder `*+Live.swift` only; **P-004** closed **T-717** — `PushNotificationCenterRouting` host delegate; optional `+Noop` / `+Unimplemented` (**T-185**) |
| `imageColor`, `openURL`, `pasteboard`, `qrCode` | `.live` | Root `*Client.swift` (inline `live`) |
| `pond` | `.live` | `SwiftUI/Components/Pond/` (ADR 0003) |

## Key default exceptions

| Key | `testValue` | `previewValue` | Notes |
| --- | --- | --- | --- |
| `appPhase` | `.live` | `.live` | Lifecycle/event hub for delegate forwarding and timing tests (**P-003**). Allowlisted in `audit_dependency_keys.sh`; do not switch to `.unimplemented` without product confirmation. |