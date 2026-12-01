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

Package-wide reduction **9→8** requires dropping both component `@unchecked` sites here (class + delegate) via **`Value: Sendable`** on `Cache` — production call sites **0** post **T-652** / **T-654** (tests only). Do not retry E-009 `LockIsolated` alone.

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

### Reduction options (do not retry E-009 `LockIsolated`)

1. **`Value: Sendable` on `Cache`** — rank **1** spike; production sites cleared **T-654**; needs green macOS CI (**T-655**).
2. **Split API** — `SendableCache<Key, Value: Sendable>` only if `Value: Sendable` on `Cache` fails CI.
3. **Alternate storage** — [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) E-009 blocks `LockIsolated<NSCache>`.

Agent order: enforce **0** production call-site budget → `Value: Sendable` constraint with macOS proof.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Cache` domain row
- [PRODUCT_GATES.md](./PRODUCT_GATES.md) — **P-002** legacy removal only (**T-446**; mesh **T-587–T-589**); no longer blocks `Cache` call sites (**T-654**)
- [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) — **P-002** SSOT
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-009
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)