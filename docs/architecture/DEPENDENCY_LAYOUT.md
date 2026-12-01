# Swift/Dependencies layout

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). All production `@Dependency` keys (except `pond`) live under `Sources/Xcore/Swift/Dependencies/`.  
Canonical key list: [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (per-key paths + [live wiring](./DEPENDENCY_REGISTRY.md#live-wiring) table, T-179).  
`*.live` implementation patterns: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) (sync holder vs async capture, E-007 / E-012).

**Total subfolders: 9** · **Total production root clients: 4** (`audit_dependency_layout.sh`). Subfolder struct clients with a dedicated `+Live` file must not define `static var live` in the main client file (T-175).

## Sync `+LiveEngine` files (**T-611**–**T-612**)

For **E-007** `LockIsolated` holders, keep wiring in `*+Live.swift` and live engines in a sibling `*+LiveEngine.swift`:

| Client | Engine | Notes |
| --- | --- | --- |
| `audioPlayer` | `LiveAudioClient` | plain `Sendable` (**T-627** / E-011) — [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md) |
| `sessionCounter` | `LiveSessionCounterClient` | `Sendable` struct — [SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md) |

`audit_dependency_layout.sh` requires both `+LiveEngine` paths and forbids engine types in `+Live.swift`.

## Platform `+LiveDelegate` files (**T-597**–**T-603**)

When a subfolder `+Live` client needs a UIKit/MapKit `NSObject` delegate, keep the `Sendable` engine in `ClientName+Live.swift` and put `Live…Delegate` in `ClientName+LiveDelegate.swift` (ADR [0010](./adr/0010-platform-live-delegates.md)). Required today: `AddressSearch/Client/AddressSearchClient+LiveDelegate.swift`, `PushNotificationsClient/PushNotificationsClient+LiveDelegate.swift`. `audit_dependency_layout.sh` requires those paths and forbids `final class Live…Delegate` in `+Live.swift`. Wiring SSOT: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) § Platform delegates.

**Folder naming:** prefer a short domain folder name (`SessionCounter/`, `RequestReview/`). Legacy `*Client` suffix folders: [LEGACY_DEPENDENCY_FOLDER_SUFFIX.md](./LEGACY_DEPENDENCY_FOLDER_SUFFIX.md) (**Total: 2**; `LEGACY_CLIENT_SUFFIX_FOLDERS`, T-189).

## Subfolders (domain clients)

| Folder | Keys |
| --- | --- |
| `AddressSearch/` | `addressSearch` (nested `Client/` folder — **only** allowed nested client package, T-187) |
| `AppMonitoring/` | `appMonitoring` |
| `AppPhase/` | `appPhase` |
| `AppStatus/` | `appStatus` |
| `AudioPlayerClient/` | `audioPlayer` |
| `HapticFeedback/` | `hapticFeedback` |
| `PushNotificationsClient/` | `pushNotifications` |
| `RequestReview/` | `requestReview` |
| `SessionCounter/` | `sessionCounter` (+ `SessionCounterPondStorage.swift` Pond `sessionCount` SSOT, T-170) |

## Root-level client files

Small, single-file clients live next to `EventsClient.swift`. They define `static var live` **in the same file** (no `+Live` split). Details and API naming: [ROOT_DEPENDENCY_CLIENTS.md](./ROOT_DEPENDENCY_CLIENTS.md). Adding a fifth root client or splitting one into `+Live` requires updating that doc, this table, `DEPENDENCY_REGISTRY.md`, and `audit_dependency_layout.sh` (`ROOT_INLINE_LIVE`, T-176).

| File | Key |
| --- | --- |
| `ImageColorClient.swift` | `imageColor` |
| `OpenURLClient.swift` | `openURL` |
| `PasteboardClient.swift` | `pasteboard` |
| `QRCodeClient.swift` | `qrCode` |

## Optional per-variant file split

**Total clients using split variant files: 1** (`audit_dependency_layout.sh`).

`PushNotificationsClient/` keeps `live` in `+Live.swift` and additionally splits `noop` / `unimplemented` into `+Noop.swift` and `+Unimplemented.swift` (large surface). SSOT: [VARIANT_SPLIT_CLIENTS.md](./VARIANT_SPLIT_CLIENTS.md). Do not add a second client folder with both `*+Noop.swift` and `*+Unimplemented.swift` without updating that doc, this total, and `VARIANT_SPLIT_CLIENTS` in the audit script (T-185).

## Host-wired subfolders (no package `+Live`)

These keys ship **unimplemented** `liveValue` defaults in Xcore; the host app (or Example) registers production behavior. SSOT: [HOST_WIRED_DEPENDENCY_CLIENTS.md](./HOST_WIRED_DEPENDENCY_CLIENTS.md). Do not add `*+Live.swift` under these folders without updating that doc, this section, and `audit_dependency_layout.sh` (`HOST_WIRED`, T-177).

| Folder | liveValue | Notes |
| --- | --- | --- |
| AppMonitoring | `.unimplemented` | Analytics / crash reporting configured in the app |
| AppStatus | `.unimplemented` | Session and app-status wiring is app-specific |

`AppPhase` is not host-wired: `AppPhaseClient` is `EventsClient<AppPhase>` with package `liveValue: .live` ([P-003](./APP_PHASE_CLIENT.md)). **Module layout** (ADR **0012** payload snapshots): [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) (**T-544**; layout audit **T-560**).

## Templates (not production keys)

| File | Role |
| --- | --- |
| `EventsClient.swift` | Host apps define typed event clients ([EVENTS_CLIENT.md](./EVENTS_CLIENT.md), ADR 0002); not ADR 0004 registration lists — [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md#composite-registration-components-not-di-keys) (**T-366**) |

Exception: `pond` → `SwiftUI/Components/Pond/` ([POND_STORAGE.md](./POND_STORAGE.md), ADR 0003).