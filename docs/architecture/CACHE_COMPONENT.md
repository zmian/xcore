# Cache component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Swift/Components/Cache/` — thread-safe in-memory storage over `NSCache` (T-297). Package `@unchecked` budget **7** (**T-439** **1+5+1**); this doc covers the sole remaining component site (`Cache` class; **T-658** / E-009e; delegate removed **T-660**).

| Artifact | Role |
| --- | --- |
| `Cache/Cache.swift` | `Cache<Key, Value: Sendable>` (`@unchecked Sendable` class **T-658**; `Value: Sendable` **T-655**) |
| `ReferenceBox` (Components root) | Boxed keys/values for `NSCache` object keys |
| `Tests/XcoreTests/CacheTests.swift` | Subscript and limits |

## Design

- **Keys** must be `Sendable & Hashable`; **values** must be `Sendable` (**T-655**). Non-`Sendable` reference types use colocated `NSCache` in the owning module (**T-652** / **T-654**).
- **Thread safety** comes from `NSCache`; the public `Cache` type stays `@unchecked Sendable` with stored `NSCache` (E-009e; plain `Sendable` failed CI **T-655**).
- **Eviction:** `NSCache` evicts under memory pressure only; **T-660** removed `willEvictValue` and `CacheNSCacheDelegate` (zero call sites).

## Do not

- Wrap `NSCache` in `LockIsolated` — reverted on macOS CI (**E-009**, T-257).
- Reintroduce `CacheNSCacheDelegate` or nested `Delegate` `NSObject` bridges — removed **T-660** (ADR **0010** naming example retired).
- Store non-`Sendable` `Value` in `Cache` — use a module-local cache holder instead.
- Retry plain `Sendable` on the `Cache` class without removing stored `NSCache` (E-009e).

## Budget / enforcement

| Annotation | Reason | Enforcement |
| --- | --- | --- |
| `Cache` class | stored `NSCache` when `Value: Sendable` | `audit_unchecked_sendable_ci_holds.sh` (E-009e **T-658**; forbid `CacheNSCacheDelegate` **T-660**) |

Package-wide reduction budget **7→6** is on dependency platform delegates — [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1** (**P-005**) — or sendable primitives ([SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md)); not a repeat of E-009 `LockIsolated` alone.

## Call-site inventory (T-400 / E-009 spike)

`audit_cache_call_sites.sh` budgets **0** production `Cache<…>` instantiations under `Sources/Xcore`. New production uses must update this doc and the audit expected count before merge.

| File | `Value` | `Sendable`? | Notes |
| --- | --- | --- | --- |
| `CacheTests.swift` | `Int` | Yes | Tests only (not counted by audit) |

**Colocated `NSCache` (not `Cache<…>`):**

| File | Holder | Notes |
| --- | --- | --- |
| `Date+LegacyFormatStyle.swift` | `FormatterCache` | **T-652**; **P-002** legacy removal — [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) |
| `ImageFetcher+Default.swift` | `ImageMemoryCache` | **T-654**; bundle/file `UIImage` memory |

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Cache` domain row
- [PRODUCT_GATES.md](./PRODUCT_GATES.md) — **P-002** legacy removal only (**T-446**; **T-459** / **T-654**; mesh **T-589**)
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-009 / E-009e
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)