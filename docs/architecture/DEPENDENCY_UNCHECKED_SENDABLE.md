# Dependency `@unchecked Sendable` index

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Hub for **Sendable erasure inside the 14 registry keys** and their `+Live` wiring (T-304). Package-wide budget: [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md). Budget **8** (**T-439** **2+5+1** — **2** sites in this hub, § Site inventory **T-422**). Component call-site spikes **T-400–T-415** are closed on non-dependency sites — [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md). Wiring patterns: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md). Failed reductions: [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md).

## Keys with `@unchecked` sites (2 sites · 2 registry keys)

| Key | Annotation | Role | Live wiring | Per-key SSOT |
| --- | --- | --- | --- | --- |
| `pushNotifications` | `LivePushNotificationsCenterDelegate` | `UNUserNotificationCenterDelegate` | E-012 async capture; engine `Sendable` | [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) (T-276); **P-004** → [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md) (**T-700** host wiring opt-in) |
| `addressSearch` | `LiveAddressSearchCompleterDelegate` | `MKLocalSearchCompleterDelegate` | E-012 async capture; engine `Sendable` | [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) (T-284); **P-005** → [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md) |

## Keys with **no** package `@unchecked` (live engines)

| Key | Live engine | Notes |
| --- | --- | --- |
| `audioPlayer` | `LiveAudioClient: Sendable` | `@MainActor` session — [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md) (**T-627** / E-011) |
| `appPhase` | `AppPhase: Sendable` | Payload SSOT ADR 0012 — [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) (**T-550**) |
| `pushNotifications` | `PushNotificationResponseSnapshot` + `finishOpenedAppFromNotificationResponse` | ADR 0012 **T-555** — [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) |
| `sessionCounter` | `LiveSessionCounterClient: Sendable` | E-007 holder only ([SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md)) |
| `hapticFeedback`, `requestReview` | Stateless `@MainActor` | E-013 ([STATELESS_LIVE_DEPENDENCY_CLIENTS.md](./STATELESS_LIVE_DEPENDENCY_CLIENTS.md)) |
| `imageColor`, `openURL`, `pasteboard`, `qrCode` | Inline `live` on root client | [ROOT_DEPENDENCY_CLIENTS.md](./ROOT_DEPENDENCY_CLIENTS.md) |
| `appMonitoring`, `appStatus` | `.unimplemented` in package | [HOST_WIRED_DEPENDENCY_CLIENTS.md](./HOST_WIRED_DEPENDENCY_CLIENTS.md) |
| `pond` | SwiftUI component | Pond concurrency **closed E-002/E-002b** — [POND_STORAGE.md](./POND_STORAGE.md) (not a `Swift/Dependencies/` file) |

Platform delegate naming + `*+LiveDelegate.swift` layout: [adr/0010-platform-live-delegates.md](./adr/0010-platform-live-delegates.md) — arc **closed T-597–T-606** (`audit_dependency_layout.sh`, `audit_unchecked_sendable_ci_holds.sh`).

## Enforcement map (`audit_unchecked_sendable_ci_holds.sh`)

| Site | CI / task |
| --- | --- |
| `LiveAudioClient` plain `Sendable` + `@MainActor` session | **T-627** / E-011 |
| `LiveAudioClient` / `sessionCounter` `.live` `LockIsolated` | E-007 |
| Push/address **no** `LockIsolated` live holder | E-012 |
| Push/address engine `Sendable` + named delegates | T-276, T-284, T-285 |
| Haptic/review **no** `LockIsolated` | E-013 |
| `PushNotificationResponseSnapshot` plain `Sendable` | T-555 |
| `AppPhase` plain `Sendable` | T-550 |

Do not change wiring or annotations here without updating the per-key SSOT doc and macOS CI evidence when applicable.

## Site inventory (**T-422**)

`audit_dependency_unchecked_sendable_sites.sh` budgets **2** `@unchecked Sendable` annotations under `Sources/Xcore/Swift/Dependencies/`:

| Symbol | File | Per-key SSOT |
| --- | --- | --- |
| `LivePushNotificationsCenterDelegate` | `PushNotificationsClient+LiveDelegate.swift` | [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) § `@unchecked` site |
| `LiveAddressSearchCompleterDelegate` | `AddressSearchClient+LiveDelegate.swift` | [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) § `@unchecked` site |

Do not add dependency `@unchecked` sites without updating this table, per-key SSOT (`DEPENDENCY_PER_KEY_LIVE_SSOT.md`), and `audit_dependency_unchecked_sendable_sites.sh`.

## Active track (post T-415, T-419)

Component `@unchecked` call-site audits are closed (**T-400–T-415**). `+LiveDelegate` file split **closed T-597–T-606**; E-007 **`+LiveEngine`** **closed T-611**–**T-619** (**T-607** pivot); **E-011** design queue **T-608** **closed T-627** (`LiveAudioClient` plain `Sendable`). Remaining **8** package annotations include **2** dependency `@unchecked` sites (delegates only). **Next levers:** **P-004** / **P-005** delegate removal (**8→7**) — [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-672**, **T-676**). Agents:

1. Read per-key SSOT before editing `+Live`, `+LiveEngine`, `+LiveDelegate`, or handler types ([DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md), **T-513**); delegate rows mesh with this hub (**T-422**, **T-578**).
2. Do not re-apply E-007/E-011–E-013 patterns from [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md).
3. Budget **8** requires macOS CI + inventory updates (**T-660** package total); **P-002**–**P-005** may block levers — [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-446**; mesh **T-589**; delegate gates **T-672** / **T-676**).
4. Session/review Pond mesh **closed** (**T-517**–**T-534**); no Pond doc work without a new ADR.
5. Product payload redesign queue: [adr/0012-sendable-event-payloads.md](./adr/0012-sendable-event-payloads.md) (**T-544**); prefer over re-trying E-rows.
6. Platform delegate reduction queue: [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) (**T-669**); **P-004** [adr/0013](./adr/0013-host-notification-center-delegate.md) + `PushNotificationCenterRouting` (**T-673**); **P-005** [adr/0014](./adr/0014-address-search-without-completer.md); do not re-apply **E-014**.

## Related

- [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) — 14 keys, live wiring table
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md) — reduction levers