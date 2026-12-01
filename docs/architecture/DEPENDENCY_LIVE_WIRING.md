# Package `*.live` wiring patterns

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for how subfolder `*+Live.swift` files wire `static var live` in macOS CI (strict concurrency). Package `@unchecked` budget **7** (**T-439** **1+5+1**; **1** dependency site in [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md); push delegate removed **T-717**). Evidence table: [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md). Product gates blocking some Sendable levers: [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-446**; doc mesh **T-587–T-589**).

## Sync closures — `LockIsolated` holder (E-007)

Use when every closure passed to the client `init` is **synchronous** and only calls sync APIs on the live engine.

```swift
let state = LockIsolated(LiveEngine())

return .init {
    state.withValue { $0.doSyncWork($0) }
}
```

**Proven:** `SessionCounterClient.live`, `AudioPlayerClient.live` (engine stays `@unchecked` when holding non-Sendable AVFoundation state; see E-011). Holder wiring stays in `+Live.swift`; engine types live in `+LiveEngine.swift` (**T-611**–**T-614**).

## Sync engines (`+LiveEngine.swift`) (**T-611**–**T-614**)

When using the E-007 `LockIsolated` holder, put the **live engine** in `*+LiveEngine.swift` — not in `*+Live.swift` (mirrors `+LiveDelegate` locality). macOS proof **`57e7ae81`** ([run 46541650184](https://github.com/zmian/xcore/actions/runs/46541650184)).

| Key | Engine type | File |
| --- | --- | --- |
| `audioPlayer` | `LiveAudioClient` | `AudioPlayerClient+LiveEngine.swift` |
| `sessionCounter` | `LiveSessionCounterClient` | `SessionCounterClient+LiveEngine.swift` |

Shape guards: `audit_dependency_layout.sh`, `audit_dependency_client_shapes.sh`, `audit_unchecked_sendable_ci_holds.sh` (E-007 holder). SSOT: [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md) § Sync `+LiveEngine`; [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md), [SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md).

## Async closures — direct engine capture (E-012)

Use when any `live` closure is `async` or returns a typed `AsyncSequence` factory. `LockIsolated.withValue` is **synchronous**; async work inside it fails to compile on CI.

```swift
let client = LiveEngine()

return .init(
    query: { try await client.query($0) },
    events: client.stream.eraseToAsyncSequence
)
```

**Proven:** `PushNotificationsClient.live`, `AddressSearchClient.live` (live engine is `Sendable`; `UNUserNotificationCenter` / MapKit `Delegate` types stay `@unchecked NSObject`; capture is method/closure reference — contrast E-007 session counter). **T-555:** UIKit `didReceive` completion stays on `LivePushNotificationsCenterDelegate` (`pendingDidReceiveCompletion`); `finishOpenedAppFromNotificationResponse` forwards to the delegate — never `LockIsolated` on the engine for that closure (E-012). **T-700:** ``live(configuration: .hostDelegate)`` skips package `center.delegate` assignment (**P-004**); default ``.live`` unchanged until Example migrates ([PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md)).

## Platform delegates (`+LiveDelegate.swift`)

When UIKit/MapKit requires an `NSObject` delegate, use a **named** `Live…Delegate` in `*+LiveDelegate.swift` — not a nested `Delegate` inside the engine type (**T-597**, **T-598**). macOS proof **`4cab0561`** ([run 46528025887](https://github.com/zmian/xcore/actions/runs/46528025887)).

| Key | Delegate type | File |
| --- | --- | --- |
| `pushNotifications` | `LivePushNotificationsCenterDelegate` | `PushNotificationsClient+LiveDelegate.swift` |
| `addressSearch` | `LiveAddressSearchCompleterDelegate` | `AddressSearchClient+LiveDelegate.swift` |

**P-004 routing (T-673):** `PushNotificationCenterRouting.swift` — canonical snapshot + foreground `AppPhase` mapping for host-owned center delegates ([adr/0013](./adr/0013-host-notification-center-delegate.md)); live delegate must call it (`ci_holds`).

Shape guards: `audit_unchecked_sendable_ci_holds.sh` (delegate file path; engine in `+Live`; T-276, T-284, T-597). ADR: [0010-platform-live-delegates.md](./adr/0010-platform-live-delegates.md). Per-key SSOT: [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md), [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md), [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md) — each § `@unchecked` site (**T-422**, doc mesh **T-578**–**T-581** via [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md)).

## Do not

- Wrap `NSCache`, `Formatter`, or `AVAudioPlayer` in `LockIsolated` only to drop `@unchecked` (E-009–E-011).
- Capture a **mutable** live struct in `@Sendable` closures without a holder (E-007, SessionCounter).

## Registry cross-links

| Key | Pattern |
| --- | --- |
| `sessionCounter`, `audioPlayer` | Sync holder + `+LiveEngine` (**T-611**–**T-612**) ([SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md) · [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md)) |
| `pushNotifications`, `addressSearch` | Async direct capture |
| `hapticFeedback` | Stateless — [STATELESS_LIVE_DEPENDENCY_CLIENTS.md](./STATELESS_LIVE_DEPENDENCY_CLIENTS.md) (E-013) |
| `requestReview` | Stateless — [STATELESS_LIVE_DEPENDENCY_CLIENTS.md](./STATELESS_LIVE_DEPENDENCY_CLIENTS.md) (E-013) |

Update this table when changing any `+Live.swift` wiring. Registry layout categories: [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md#live-wiring).

`audit_unchecked_sendable_ci_holds.sh` enforces E-007 holders on `sessionCounter` / `audioPlayer` and forbids E-012 holders on `pushNotifications` / `addressSearch`.