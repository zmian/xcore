# Dependency `@unchecked Sendable` index

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). **Budget **7**** (**T-439** **1+5+1**). **Remaining **7**** package `@unchecked` annotations post **T-717** (push delegate removed). Pond component track closed **T-534**. Hub for **Sendable erasure inside the 14 registry keys** and their `+Live` wiring (T-304). Package-wide budget: [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md). Budget **7** (**T-439** **1+5+1** — **1** site in this hub, § Site inventory **T-422**). Component call-site spikes **T-400–T-415** are closed on non-dependency sites — [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md). Wiring patterns: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md). Failed reductions: [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md).

## Keys with `@unchecked` sites (1 site · 1 registry key)

| Key | Annotation | Role | Live wiring | Per-key SSOT |
| --- | --- | --- | --- | --- |
| `addressSearch` | `LiveAddressSearchCompleterDelegate` | `MKLocalSearchCompleterDelegate` | E-012 async capture; engine `Sendable` | [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) (T-284); observe **T-702**; `fromCompletionDisplayStrings` **T-728**; `fromMapItems` **T-734**; **P-005** prep **T-733** / `addressSearchRequest` **T-737** → [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md) |

**Resolved T-717 / P-004:** `pushNotifications` no longer has a package `@unchecked` site — host-owned notification center delegate.

## Keys with **no** package `@unchecked` (live engines)

| Key | Live engine | Notes |
| --- | --- | --- |
| `pushNotifications` | `LivePushNotificationsClient: Sendable` + `PushNotificationResponseSnapshot` + `PushNotificationCenterRouting` | **T-717** host-only live — [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) |
| `audioPlayer` | `LiveAudioClient: Sendable` | `@MainActor` session — [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md) (**T-627** / E-011) |
| `appPhase` | `AppPhase: Sendable` | Payload SSOT ADR 0012 — [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) (**T-550**) |
| `sessionCounter` | `LiveSessionCounterClient: Sendable` | E-007 holder only ([SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md)) |
| `hapticFeedback`, `requestReview` | Stateless `@MainActor` | E-013 ([STATELESS_LIVE_DEPENDENCY_CLIENTS.md](./STATELESS_LIVE_DEPENDENCY_CLIENTS.md)) |
| `imageColor`, `openURL`, `pasteboard`, `qrCode` | Inline `live` on root client | [ROOT_DEPENDENCY_CLIENTS.md](./ROOT_DEPENDENCY_CLIENTS.md) |
| `appMonitoring`, `appStatus` | `.unimplemented` in package | [HOST_WIRED_DEPENDENCY_CLIENTS.md](./HOST_WIRED_DEPENDENCY_CLIENTS.md) |
| `pond` | SwiftUI component | Pond concurrency **closed E-002/E-002b** — [POND_STORAGE.md](./POND_STORAGE.md) (not a `Swift/Dependencies/` file) |

Platform delegate naming + address `*+LiveDelegate.swift` layout: [adr/0010-platform-live-delegates.md](./adr/0010-platform-live-delegates.md). Push delegate split removed **T-717**.

## Site inventory (**T-422**)

`audit_dependency_unchecked_sendable_sites.sh` budgets **1** `@unchecked Sendable` annotation under `Sources/Xcore/Swift/Dependencies/`:

| Symbol | File | Per-key SSOT |
| --- | --- | --- |
| `LiveAddressSearchCompleterDelegate` | `AddressSearchClient+LiveDelegate.swift` | [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) |

Push host routing uses plain `Sendable` types — **T-717**.

Platform delegate file split closed **T-597–T-606** (**T-607**). E-011 `LiveAudioClient` plain `Sendable` closed **T-608** (**T-627**).

## Active track (post T-415, T-419)

**E-007** `+LiveEngine` audio/session closed **T-611**–**T-618** (closed T-619). E-011 closed T-627.

Ranked levers: [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) (**T-669**). **P-004** closed **T-717** — [adr/0013-host-notification-center-delegate.md](./adr/0013-host-notification-center-delegate.md); [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md) (**T-688**). **P-005** remains open — [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md).

## Enforcement map (`audit_unchecked_sendable_ci_holds.sh`)

See [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) and [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md).

Do not change wiring or annotations here without updating the per-key SSOT doc and macOS CI evidence when applicable.