# `@unchecked Sendable` inventory

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Living snapshot of deliberate Sendable erasure in `Sources/Xcore`. **Total: 7 annotations** (regenerate with `make audit-architecture`). **Site buckets (T-439):** **1+5+1** — dependency / primitives / components (§ below). SSOT mesh: [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md) (T-307).

Agents: prefer `LockIsolated`, frozen `static let`, or `ReferenceBox` before adding new `@unchecked Sendable`. Never combine with `nonisolated(unsafe)` (ADR 0006). Reduction queue: [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md). macOS CI failures: [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md). Product gates **P-002** / **P-003** may block lowering the count — [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-446**; doc mesh **T-587–T-589**).

## Enforced site inventories (**T-439**)

| Bucket | Sites | Doc | Audit |
| --- | --- | --- | --- |
| `Swift/Dependencies/` | 1 | [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) § Site inventory (**T-422**) | `audit_dependency_unchecked_sendable_sites.sh` |
| Sendable primitives (4 files) | 5 | [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) § Site inventory (**T-425**) | `audit_sendable_primitives_sites.sh` |

Component call-site spikes (**T-400–T-415**) cover the remaining **1** component annotation (`Cache` class only; **T-660** removed `CacheNSCacheDelegate`). Do not add dependency or primitive `@unchecked` sites without updating the table, hub doc, and audit.

## Canonical primitives (conditional conformance)

See [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) (T-303; site inventory **T-425**).

| Location | Role |
| --- | --- |
| `ExtensibleByAssociatedObject.swift` | `AssociatedObjectKey` (E-003) |
| `ReferenceBox.swift` | `ReferenceBox` / `MutableReferenceBox` when `Value: Sendable` |
| `Weak.swift` | `Weak` when `Value: Sendable` |
| `ValuePublisher.swift` | `ValuePublisher` when `Output: Sendable` (E-004) |

## Dependency clients (live + handlers)

Hub: [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) (T-304; site inventory **T-422**).

| Location | Role |
| --- | --- |
| `PushNotificationsClient+LiveDelegate.swift` | `LivePushNotificationsCenterDelegate` (`NSObject` + `UNUserNotificationCenterDelegate`; engine is `Sendable`, T-276) |

**Resolved (Round 575 / T-664):** `LiveAddressSearchCompleterDelegate` is `@MainActor` only (`AddressSearchCompleterSessions`); budget **8→7** (**1+5+1**).

**Resolved (ADR 0012):** `AppPhase` plain `Sendable` (**T-550**); `NotificationReceivedHandler` removed — ``PushNotificationResponseSnapshot`` + ``finishOpenedAppFromNotificationResponse()`` (**T-555**).

## Components (shared mutable or UIKit bridges)

| Location | Role |
| --- | --- |
| `Cache.swift` | `Cache` class `@unchecked` when `Value: Sendable` (stored `NSCache`; **T-658** / E-009e) — [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) |

**Resolved (Round 571 / T-660):** `CacheNSCacheDelegate` and `willEvictValue` removed (zero call sites); budget **9→8** (**2+5+1**).

**Resolved (Round 86):** `AddressSearchClient` is a struct client; live engine marked `@unchecked Sendable` for closure wiring (T-107). Deletes public protocol + conformer types.

**Resolved (Round 91):** `AddressSearchResult` is a `Sendable` struct; resolve uses natural-language `MKLocalSearch.Request` (T-113).

**Attempted (Round 93):** `UserDefaultsPond` plain `Sendable` (stored `UserDefaults`) reverted — `UserDefaults` not `Sendable` on macOS CI (T-115).

**Resolved (Round 552 / T-641):** `UserDefaultsPond` uses `suiteName` backend (no stored `UserDefaults`); budget **11→10** (**2+5+3**). Breaking: `init(suiteName:)` / `.userDefaults(suiteName:)` replace `init(_: UserDefaults)`.

**Resolved (Round 554 / T-643):** `PondKey.Storage` uses `KeychainAuthenticationPolicy` token (no stored `AuthenticationPolicy`); budget **10→9** (**2+5+2**). Breaking: `keychain(policy:)` takes `KeychainAuthenticationPolicy`; use `Storage.keychain(authenticationPolicy:)` for `AuthenticationPolicy` values.

**Attempted (Round 566 / T-655):** `Cache` plain `Sendable` when `Value: Sendable` reverted — stored `NSCache` not `Sendable` on macOS CI (E-009e; **T-658**). **`Value: Sendable` retained** (production call sites **0** via **T-652** / **T-654**); budget **8→9** (**2+5+2**). Breaking: `Cache` no longer accepts non-`Sendable` `Value` types.

**Attempted (Round 94):** Delete `RegexValidationPattern`; reverted — `Regex<Output>` not `Sendable` in `@Sendable` closure on CI (T-116/T-121).

**Attempted (Round 95):** `Publisher.done` `LockIsolated` set; reverted — `AnyCancellable` not `Sendable` in `@Sendable` closures on CI (T-117/T-122).

**Attempted (Round 96):** `AssociatedObjectKey` plain `Sendable` reverted — `UnsafeRawPointer` not `Sendable` on CI (T-118).

**Attempted (Round 97):** `ValuePublisher` plain conditional `Sendable` reverted — `CurrentValueSubject` not `Sendable` (T-119).

**Resolved (Round 68):** `ImageDownloaderCancelToken` uses `@Sendable` closure; `CompositeImageFetcher` and `MockAnalyticsProvider` are `Sendable` via `LockIsolated` (T-083).

**Resolved (Round 69):** `CAMediaTimingFunction` presets use frozen `static let`; `SessionAwareCache` is `Sendable` via `LockIsolated` session state (T-084).

**Resolved (Round 70):** `Analytics` hub state behind `LockIsolated` (T-085).

**Resolved (Round 71):** `LiveSessionCounterClient` observation task in `LockIsolated` (T-086).

**Resolved (Round 224 / T-248–T-249):** `LiveSessionCounterClient` is a `Sendable` struct; `.live` wires through `LockIsolated` for `@Sendable` closures; observation uses `@Dependency` in `Task` (budget **21→20**).

**Resolved (Round 226 / T-251):** `SessionAwareCache` is a `Sendable` struct; app-phase observation via `Task` + `@Dependency(\.appPhase)` (budget **20→19**).

**Attempted (Round 228 / T-254):** `LiveAudioClient` `Sendable` struct reverted — `AVAudioPlayer` in `LockIsolated.withValue` (E-011); `.live` keeps `LockIsolated` holder (E-007).

**Resolved (Round 228 / T-260):** `LiveAudioClient` `@unchecked` + `NSLock`; holder wiring retained (budget **19→18** net after T-256).

**Resolved (Round 539 / T-627):** `LiveAudioClient` plain `Sendable` — `@MainActor` `LiveAudioPlayerSession` for `AVAudioPlayer` (E-011); E-007 `LockIsolated` holder unchanged; budget **16→15**.

**Resolved (Round 545 / T-633):** `Publisher.done(_:)` uses per-call `DoneSubscriptionLifetime` (no global `@unchecked` holder); budget **15→14** (**2+5+7**).

**Resolved (Round 546 / T-635):** `FormatterCodingFormatStyle` removed; tests use `.string` `DateFormatter` closures; budget **14→13** (**2+5+6**).

**Resolved (Round 548 / T-637):** `RegexValidationPattern` removed with `regex(Regex)` overload; budget **13→12** (**2+5+5**).

**Resolved (Round 549 / T-639):** `Popup.TransitionStorage` removed; `Popup.Transition` token + `anyTransition`; budget **12→11** (**2+5+3**). Breaking: `Popup.Style.init` takes `Popup.Transition`.

**Resolved (Round 229 / T-256):** `LiveAddressSearchClient` is plain `Sendable` (`LiveAddressSearchCompleterDelegate` stays `@unchecked`) (budget **19→18**).

**Resolved (Round 247 / T-276):** `LivePushNotificationsClient` is plain `Sendable` (`LivePushNotificationsCenterDelegate` stays `@unchecked`; budget unchanged).

**Resolved (Round 247 / T-284):** `LiveAddressSearchCompleterDelegate` extracted (naming; budget unchanged).

**Attempted (Round 229 / T-255):** `FormatterCodingFormatStyle` `LockIsolated<Formatter>` reverted — macOS CI `f9df3b6d` (E-010).

**Attempted (Round 230 / T-257):** `Cache` `LockIsolated<NSCache>` reverted — macOS CI `ee291f83` (E-009); budget stays **16**.

**Resolved (Round 72):** `Money.Appearance` global styling via `LockIsolated` (T-087).

**Attempted (Round 73):** `Popup.TransitionStorage` plain `Sendable` reverted — `AnyTransition` is not `Sendable` on macOS CI (T-088).

Regressions: `BuildTools/Scripts/audit_unchecked_sendable_inventory.sh` compares live count to the total above.