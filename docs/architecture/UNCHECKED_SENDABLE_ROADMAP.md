# `@unchecked Sendable` reduction roadmap

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Agent queue for lowering the budget in [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) (ADR 0007).  
**Open annotations: 18** (must match `make audit-architecture`).  
**CI holds:** do not re-attempt patterns in [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) (`audit_unchecked_sendable_ci_holds.sh`, incl. E-009 `Cache`).

## Active code track (post T-395)

Events/composites doc mesh **T-366–T-391** is closed ([TASK_POOL.md](./TASK_POOL.md)). Do **not** retry E-001–E-013 patterns without a new API design. Eligible next work:

| Priority | Site | Requirement |
| --- | --- | --- |
| Design spike | `Cache` (E-009) | Call-site inventory + reduction options — [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) (**T-400**) |
| Design spike | `RegexValidationPattern` (E-005) | Call-site inventory + removal options — [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md) (**T-402**) |
| Design spike | `FormatterCodingFormatStyle` (E-010) | Call-site inventory + bridge options — [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md) (**T-404**) |
| Product / API | `NotificationReceivedHandler`, `AppPhase` | Payload APIs (T-290, T-291; **P-003** is dependency defaults only) |
| Design spike | `DoneSubscriberCancellables` (E-006) | Call-site inventory — [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md) (**T-408**) |
| Design spike | `TransitionStorage` (E-001) | Call-site inventory — [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) (**T-412**) |
| Design spike | `UserDefaultsPond` (E-002) | Call-site inventory — [POND_STORAGE.md](./POND_STORAGE.md) (**T-415**) |
| Keep | Primitives E-003–E-004 | Conditional `@unchecked` — [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) |

Budget changes require green macOS CI plus [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) and [GOVERNANCE_METRICS.md](./GOVERNANCE_METRICS.md).

## Component call-site spikes (closed **T-400–T-415**)

Enforced inventories: [CACHE_COMPONENT.md](./CACHE_COMPONENT.md), [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md), [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md), [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md), [POPUP_COMPONENT.md](./POPUP_COMPONENT.md), [POND_STORAGE.md](./POND_STORAGE.md) — see [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md). **41** Linux audits; macOS proof per [TASK_POOL.md](./TASK_POOL.md).

## Primitives (keep conditional `@unchecked`)

Doc: [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) (T-303).

| File | Site |
| --- | --- |
| `ReferenceBox.swift` | `ReferenceBox` / `MutableReferenceBox` extensions |
| `Weak.swift` | `Weak` extension |
| `ValuePublisher.swift` | `ValuePublisher` (E-004) |
| `ExtensibleByAssociatedObject.swift` | `AssociatedObjectKey` (E-003) |

## Dependency / live clients

Index: [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md).

| File | Site | Next lever |
| --- | --- | --- |
| `AddressSearchClient+Live.swift` | `LiveAddressSearchCompleterDelegate` | `NSObject` + `MKLocalSearchCompleter` (T-284) |
| `CodingFormatStyle+Formatter.swift` | `FormatterCodingFormatStyle` | `Formatter` bridge (E-010) |
| `AudioPlayerClient+Live.swift` | `LiveAudioClient` | `AVAudioPlayer` (E-011); `NSLock` holder |
| `PushNotificationsClient+Live.swift` | `LivePushNotificationsCenterDelegate` | `UNUserNotificationCenterDelegate` (engine `Sendable`, T-276) |
| `PushNotificationsClient.swift` | `NotificationReceivedHandler` | UIKit completion closures |
| `AppPhaseClient.swift` | `AppPhase` enum | UIKit payload types (**P-003**) |

## Components

| File | Site | Next lever |
| --- | --- | --- |
| `Cache.swift` | `Cache`, `CacheNSCacheDelegate` | `NSCache` not `Sendable` (E-009); need `Value: Sendable` or redesign |
| `Publisher+Extensions.swift` | `DoneSubscriberCancellables` | `AnyCancellable` set (`LockIsolated` reverted T-122) |
| `ValidationRule+Rules.swift` | `RegexValidationPattern` | `Regex` holder (direct capture reverted T-121) |
| `Popup.swift` | `TransitionStorage` | `AnyTransition` (plain `Sendable` reverted T-088) |
| `PondKey.swift` | `Storage` | `AuthenticationPolicy` — [POND_STORAGE.md](./POND_STORAGE.md) |
| `Pond+UserDefaults.swift` | `UserDefaultsPond` | E-002 — [POND_STORAGE.md](./POND_STORAGE.md) (T-302) |

## Resolved in this PR

- `AddressSearchResult.swift` (T-113) — struct `Sendable`
- `SessionAwareCache.swift` (T-251) — `Sendable` struct
- `AddressSearchClient+Live.swift` (T-256) — `LiveAddressSearchClient` plain `Sendable`
- `PushNotificationsClient+Live.swift` (T-276) — `LivePushNotificationsClient` plain `Sendable`; delegate split (budget unchanged)

## Budget holds (enforced, not E-rows)

| Site | Guard | Lever |
| --- | --- | --- |
| `NotificationReceivedHandler` | T-290 `ci_holds` | Public event API redesign |
| `AppPhase` | T-291 `ci_holds` | UIKit payload redesign (**P-003** is test defaults only) |

Update this file whenever the live count changes.