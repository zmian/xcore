# Cache component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Swift/Components/Cache/` — thread-safe in-memory storage over `NSCache` (T-297). Package `@unchecked` budget **9** (**T-439** **2+5+2**); this doc covers **2** of **3** component sites (**T-400**).

| Artifact | Role |
| --- | --- |
| `Cache/Cache.swift` | Public `Cache<Key, Value>` + `CacheNSCacheDelegate` |
| `ReferenceBox` (Components root) | Boxed keys/values for `NSCache` object keys |
| `Tests/XcoreTests/CacheTests.swift` | Subscript, limits, eviction callback |

## Design

- **Keys** must be `Sendable & Hashable`; **values** are not required to be `Sendable` (reference types may be stored).
- **Thread safety** comes from `NSCache`; the public type is `@unchecked Sendable` because stored `Value` may not be `Sendable` (see [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md)).
- **Eviction:** optional `@Sendable (Value) -> Void` via `NSCacheDelegate` on a file-private `CacheNSCacheDelegate` — same **Sendable engine + platform delegate** idea as dependency `+Live` / `+LiveDelegate` ([adr/0010-platform-live-delegates.md](./adr/0010-platform-live-delegates.md); component stays colocated, **T-597**–**T-601** for dependencies).

## Do not

- Wrap `NSCache` in `LockIsolated` — reverted on macOS CI (**E-009**, T-257).
- Reintroduce nested type names like `Delegate` for the `NSObject` bridge; use `CacheNSCacheDelegate`.

## Budget / enforcement

| Annotation | Reason | Enforcement |
| --- | --- | --- |
| `Cache<…>` | `Value` not constrained to `Sendable` | Inventory count |
| `CacheNSCacheDelegate` | `NSObject` + `NSCacheDelegate` | `audit_unchecked_sendable_ci_holds.sh` (T-295) |

Package-wide reduction **9→8** requires dropping both component `@unchecked` sites here (class + delegate) via `Value: Sendable` and/or caller migration — **blocked by P-002** on `Date+LegacyFormatStyle.swift` until product sign-off. Do not retry E-009 `LockIsolated` alone.

## Call-site inventory (T-400 / E-009 spike)

`audit_cache_call_sites.sh` budgets **1** production `Cache<…>` instantiation under `Sources/Xcore`. New uses must update this table and the audit expected count before merge.

| File | `Value` | `Sendable`? | Notes |
| --- | --- | --- | --- |
| `ImageFetcher+Default.swift` | `UIImage` | No | Cocoa/UIKit reference cache |
| `CacheTests.swift` | `Int` | Yes | Tests only (not counted by audit) |

**P-002 / legacy formatters:** `Date+LegacyFormatStyle.swift` uses file-private `NSCache` inside `FormatterCache` (not `Cache<…>`) — **T-652** decouple; removal still **P-002** — [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md).

### Reduction options (do not retry E-009 `LockIsolated`)

1. **`Value: Sendable` on `Cache`** — could drop the class-level `@unchecked` after migrating the remaining production site (e.g. image bytes/`Sendable` wrapper at fetcher; formatters already colocated **T-652**).
2. **Split API** — add `SendableCache<Key, Value: Sendable>` as plain `Sendable`; keep `Cache` for non-Sendable values until callers migrate (budget unchanged until callers move).
3. **Alternate storage** — only with a new design and green macOS CI; [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) E-009 blocks `LockIsolated<NSCache>`.

Agent order: enforce call-site budget → prefer split or **P-002** before a breaking `Value: Sendable` constraint on the existing type.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Cache` domain row
- [PRODUCT_GATES.md](./PRODUCT_GATES.md) — **P-002** blocks `Value: Sendable` here (**T-446**; mesh **T-587–T-589**)
- [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) — **P-002** SSOT
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-009
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)