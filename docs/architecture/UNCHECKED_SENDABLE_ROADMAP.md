# `@unchecked Sendable` reduction roadmap

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Agent queue for lowering the budget in [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) (ADR 0007; site buckets **T-439**: **5+5+8**).  
**Open annotations: 18** (must match `make audit-architecture`).  
**CI holds:** do not re-attempt patterns in [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) (`audit_unchecked_sendable_ci_holds.sh`, incl. E-009 `Cache`).  
**Product gates:** [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-446**; **P-002**, **P-003**).

## Active code track (post T-395)

Events/composites doc mesh **T-366–T-391** is closed ([TASK_POOL.md](./TASK_POOL.md)). Session/review Pond enforcement **T-517**–**T-534** is closed ([LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md)). Do **not** retry E-001–E-013 patterns without a new API design. Eligible next work:

| Priority | Site | Requirement |
| --- | --- | --- |
| Dependency | Live clients + handlers (**5** sites) | Per-key SSOT + `ci_holds` — [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) (**T-419**, **T-422**) |
| Product / API | `NotificationReceivedHandler`, `AppPhase` | Payload APIs (T-290, T-291; **P-003** defaults only); design queue [adr/0012-sendable-event-payloads.md](./adr/0012-sendable-event-payloads.md) (**T-544**) |
| Product | `Date.LegacyFormatStyle` | Removal gate **P-002** blocks Cache `Value: Sendable` migration |
| Keep | Primitives E-003–E-004 | Conditional `@unchecked` — [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) |
| Done | Component call-site spikes | **T-400–T-415** — [§ below](#component-call-site-spikes-closed-t-400t-415) |

Budget changes require green macOS CI plus [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) and [GOVERNANCE_METRICS.md](./GOVERNANCE_METRICS.md).

## Component call-site spikes (closed **T-400–T-415**)

Enforced inventories: [CACHE_COMPONENT.md](./CACHE_COMPONENT.md), [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md), [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md), [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md), [POPUP_COMPONENT.md](./POPUP_COMPONENT.md), [POND_STORAGE.md](./POND_STORAGE.md) — see [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md). Tasks **T-400**, **T-402**, **T-404**, **T-408**, **T-412**, **T-415**. Dependency sites: [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) (**T-422**). Primitives: [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) (**T-425**). **44** Linux audits; macOS proof per [TASK_POOL.md](./TASK_POOL.md).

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