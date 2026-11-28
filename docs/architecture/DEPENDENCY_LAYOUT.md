# Swift/Dependencies layout

All production `@Dependency` keys (except `pond`) live under `Sources/Xcore/Swift/Dependencies/`.  
Canonical key list: [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md).

**Total subfolders: 9** · **Total production root clients: 4** (`audit_dependency_layout.sh`). Subfolder struct clients with a dedicated `+Live` file must not define `static var live` in the main client file (T-175).

## Subfolders (domain clients)

| Folder | Keys |
| --- | --- |
| `AddressSearch/` | `addressSearch` |
| `AppMonitoring/` | `appMonitoring` |
| `AppPhase/` | `appPhase` |
| `AppStatus/` | `appStatus` |
| `AudioPlayerClient/` | `audioPlayer` |
| `HapticFeedback/` | `hapticFeedback` |
| `PushNotificationsClient/` | `pushNotifications` |
| `RequestReview/` | `requestReview` |
| `SessionCounter/` | `sessionCounter` (+ `SessionCounterPondStorage.swift` Pond `sessionCount` SSOT, T-170) |

## Root-level client files

| File | Key |
| --- | --- |
| `ImageColorClient.swift` | `imageColor` |
| `OpenURLClient.swift` | `openURL` |
| `PasteboardClient.swift` | `pasteboard` |
| `QRCodeClient.swift` | `qrCode` |

## Templates (not production keys)

| File | Role |
| --- | --- |
| `EventsClient.swift` | Host apps define typed event clients (see ADR 0002) |

Exception: `pond` → `SwiftUI/Components/Pond/` (ADR 0003).