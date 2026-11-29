# `@unchecked Sendable` — macOS CI evidence

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for reduction attempts that **failed** `build-test-lint` on GitHub Actions (strict concurrency). Agents must not re-apply these patterns without a new lever (API redesign, not `LockIsolated` alone).

| ID | Site | Attempt | CI failure | Tasks |
| --- | --- | --- | --- | --- |
| E-001 | `Popup.TransitionStorage` | plain `Sendable` | `AnyTransition` not `Sendable` | T-088 |
| E-002 | `UserDefaultsPond` | plain `Sendable` | `UserDefaults` not `Sendable` | T-115 |
| E-003 | `AssociatedObjectKey` | plain `Sendable` | `UnsafeRawPointer` stored property | T-118 |
| E-004 | `ValuePublisher` | conditional `Sendable` | `CurrentValueSubject` stored property | T-119 |
| E-005 | `ValidationRule.regex(Regex)` | delete `RegexValidationPattern` | `Regex<Output>` capture in `@Sendable` closure | T-116, T-121 |
| E-006 | `Publisher.done` | `LockIsolated<Set<AnyCancellable>>` | `AnyCancellable` not `Sendable` in `@Sendable` closure | T-117, T-122 |
| E-007 | `SessionCounterClient.live` | capture `var` live struct in `@Sendable` closures | reference to captured var in concurrently-executing code | T-248, T-249 |
| E-008 | `SessionAwareCache.init` | `Task` captures `self` storage in `init` | mutable capture of `inout` parameter `self` | T-251, T-252 |
| E-009 | `Cache` | `LockIsolated<NSCache<…>>` + plain `Sendable` | `NSCache` not `Sendable`; `Value?` in `@Sendable` `withValue` | T-257 |
| E-010 | `FormatterCodingFormatStyle` | `LockIsolated<Formatter>` | `Formatter` not `Sendable`; `Output` in `@Sendable` `withValue` | T-255 |
| E-011 | `LiveAudioClient` | `Sendable` struct + `LockIsolated<AVAudioPlayer?>` | `AVAudioPlayer` capture in `@Sendable` `withValue` | T-254 |
| E-012 | `PushNotificationsClient.live` | `LockIsolated` holder on async live client | async body in sync `withValue`; `events` type erasure | T-262 |

**Enforced:** `audit_unchecked_sendable_ci_holds.sh` (ADR 0009; canonical holders / annotations for E-003–E-006, E-009–E-011). E-007 / E-008 are documentation-only (`LockIsolated` holder for `.live` when closures are **sync**; local `LockIsolated` lets in `init` `Task`s). E-012 is documentation-only for async `+Live` clients.