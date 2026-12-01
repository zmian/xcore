# `@unchecked Sendable` — macOS CI evidence

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for reduction attempts that **failed** `build-test-lint` on GitHub Actions (strict concurrency). Package budget **7** (**T-439** **1+5+1**). Agents must not re-apply these patterns without a new lever (API redesign, not `LockIsolated` alone). E-011 closed T-627 (`LiveAudioClient` plain `Sendable`) — see [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md).

| ID | Site | Attempt | CI failure | Tasks |
| --- | --- | --- | --- | --- |
| E-001 | `Popup.TransitionStorage` | plain `Sendable` | `AnyTransition` not `Sendable` | T-088; hold T-300; **closed T-639** — `Popup.Transition` ([POPUP_COMPONENT.md](./POPUP_COMPONENT.md)) |
| E-002 | `UserDefaultsPond` | plain `Sendable` (stored `UserDefaults`) | `UserDefaults` not `Sendable` | T-115; **closed T-641** — `suiteName` backend ([POND_STORAGE.md](./POND_STORAGE.md)) |
| E-002b | `PondKey.Storage` | plain `Sendable` (stored `AuthenticationPolicy`) | `AuthenticationPolicy` not `Sendable` | **closed T-643** — `KeychainAuthenticationPolicy` token ([POND_STORAGE.md](./POND_STORAGE.md)) |
| E-003 | `AssociatedObjectKey` | plain `Sendable` | `UnsafeRawPointer` stored property | T-118; [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) |
| E-004 | `ValuePublisher` | conditional `Sendable` | `CurrentValueSubject` stored property | T-119; [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) |
| E-005 | `ValidationRule.regex(Regex)` | delete `RegexValidationPattern` | `Regex<Output>` capture in `@Sendable` closure | T-116, T-121; **removed overload T-637** — [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md) |
| E-006 | `Publisher.done` | `LockIsolated<Set<AnyCancellable>>` | `AnyCancellable` not `Sendable` in `@Sendable` closure | T-117, T-122 |
| E-006b | `Publisher.done` global holder | `DoneSubscriberCancellables` `@unchecked` | superseded — per-call `DoneSubscriptionLifetime` (**T-633**) |
| E-006c | `Publisher.done` nested holder | `final class` inside generic `done` | `cannot be nested in generic function`; use file-private class (**T-634**) |
| E-007 | `SessionCounterClient.live` | capture `var` live struct in `@Sendable` closures | reference to captured var in concurrently-executing code | T-248, T-249 |
| E-008 | `SessionAwareCache.init` | `Task` captures `self` storage in `init` | mutable capture of `inout` parameter `self` | T-251, T-252 |
| E-009 | `Cache` | `LockIsolated<NSCache<…>>` + plain `Sendable` | `NSCache` not `Sendable`; `Value?` in `@Sendable` `withValue` | T-257; `Value: Sendable` retained; class stays `@unchecked` (**E-009e**) |
| E-009e | `Cache` | plain `Sendable` + stored `NSCache` | stored `NSCache` not `Sendable` | **T-658** — revert **T-655**; `Value: Sendable` + `@unchecked` class; budget **8→9** |
| E-009c | `ImageMemoryCache` | `Sendable` + stored `NSCache` | `NSCache` not `Sendable` in `Sendable`-conforming class | **T-656** — file-private class without `Sendable` (colocated **T-654**) |
| E-009d | `FormatterCache` | `Sendable` + stored `NSCache` | `NSCache` not `Sendable` in `Sendable`-conforming class | **T-657** — nested class without `Sendable` (colocated **T-652**) |
| E-010 | `FormatterCodingFormatStyle` | `LockIsolated<Formatter>` | `Formatter` not `Sendable`; `Output` in `@Sendable` `withValue` | T-255; **removed** type **T-635** (use `.string` / `.date` — [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md)) |
| E-011 | `LiveAudioClient` | `Sendable` struct + `LockIsolated<AVAudioPlayer?>` | `AVAudioPlayer` capture in `@Sendable` `withValue` | T-254 |
| E-012 | `PushNotificationsClient.live` | `LockIsolated` holder on async live client | async body in sync `withValue`; `events` type erasure | T-262 |
| E-013 | `HapticFeedbackClient.live`, `RequestReviewClient.live` | `LockIsolated` holder on stateless `@MainActor` live | Preventive (no engine; mirrors E-012 misuse) | T-275 |
| E-014 | `LiveAddressSearchCompleterDelegate` | `@MainActor` on delegate class (with or without `@unchecked`) | `MKLocalSearchCompleterDelegate` conformance crosses into main actor-isolated code | **T-664** / **T-667** reverted; keep `LockIsolated(MKLocalSearchCompleter)` (**T-284**) |

## Recording macOS proof (agents)

1. Treat **`gh run` / check-run `conclusion: success`** as authoritative — not subscription callbacks alone.
2. **Cancelled** jobs with annotation *"job was not acquired by Runner"* are **hosted macOS queue capacity**, not compile failures (see run **46708160399** on **`d8af202b`**).
3. PR CI **`concurrency: cancel-in-progress`** — batch commits; avoid rapid pushes on governance branches.

**Proven (T-722):** **P-004** / **T-717** — delete `LivePushNotificationsCenterDelegate`; host-only live; macOS green **`53e963db`** ([run 46658350768](https://github.com/zmian/xcore/actions/runs/46658350768)); budget **8→7**.

**Proven (T-730):** **T-728** mapper refactor + supplemental tests; macOS green **`92640c54`** ([run 46663694328](https://github.com/zmian/xcore/actions/runs/46663694328)); budget **7** unchanged (**P-005** gate).

**Proven (T-735):** **T-733**/**T-734** `searchResponse` / `suggestionResults` / `fromMapItems` (**P-005** prep; delegate unchanged); macOS green **`2b1fb560`** ([run 46676706630](https://github.com/zmian/xcore/actions/runs/46676706630)); budget **7**.

**Proven (T-738):** **T-737** `addressSearchRequest` SSOT; macOS green **`d32758c1`** ([run 46685295434](https://github.com/zmian/xcore/actions/runs/46685295434)); budget **7**; delegate unchanged.

**Proven (T-741):** **P-005** prep doc mesh **T-739**–**T-745**; macOS green **`56e3a891`** ([run 46690107891](https://github.com/zmian/xcore/actions/runs/46690107891)); budget **7**; delegate unchanged.

**Proven (T-748):** **T-747**–**T-753** placement + **AGENTS** routers; macOS green **`9c90a8ef`** ([run 46717150183](https://github.com/zmian/xcore/actions/runs/46717150183)); budget **7**; delegate unchanged (**P-005** gate).

**Proven (T-764):** **T-763** `AddressSearchResult.request()` supplemental test; macOS green **`15954855`** ([run 46735301629](https://github.com/zmian/xcore/actions/runs/46735301629)); budget **7**; delegate unchanged.

**Enforced:** `audit_unchecked_sendable_ci_holds.sh` (ADR 0009; E-003–E-014). E-007: require `LockIsolated` holders on sync `SessionCounter` / `AudioPlayer` `.live`. E-008 / E-013: doc-only (`LockIsolated` in `init` `Task`s; stateless lives). **Budget holds (ADR 0012):** `PushNotificationResponseSnapshot` required (**T-555**); `NotificationReceivedHandler` removed. **`AppPhase`** plain `Sendable` (**T-550**). (**P-003** for `AppPhase` defaults only). See [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md). **Product gates:** **P-002** legacy removal; **P-004** closed **T-717** (**8→7**); **P-005** delegate **7→6** — [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-446**; mesh **T-589**; ADR **0013** / **0014**).