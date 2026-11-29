# Cache component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Swift/Components/Cache/` — thread-safe in-memory storage over `NSCache` (T-297).

| Artifact | Role |
| --- | --- |
| `Cache/Cache.swift` | Public `Cache<Key, Value>` + `CacheNSCacheDelegate` |
| `ReferenceBox` (Components root) | Boxed keys/values for `NSCache` object keys |
| `Tests/XcoreTests/CacheTests.swift` | Subscript, limits, eviction callback |

## Design

- **Keys** must be `Sendable & Hashable`; **values** are not required to be `Sendable` (reference types may be stored).
- **Thread safety** comes from `NSCache`; the public type is `@unchecked Sendable` because stored `Value` may not be `Sendable` (see [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md)).
- **Eviction:** optional `@Sendable (Value) -> Void` via `NSCacheDelegate` on a file-private `CacheNSCacheDelegate` — same **platform delegate** pattern as push/address live clients ([adr/0010-platform-live-delegates.md](./adr/0010-platform-live-delegates.md), T-294–T-295).

## Do not

- Wrap `NSCache` in `LockIsolated` — reverted on macOS CI (**E-009**, T-257).
- Reintroduce nested type names like `Delegate` for the `NSObject` bridge; use `CacheNSCacheDelegate`.

## Budget / enforcement

| Annotation | Reason | Enforcement |
| --- | --- | --- |
| `Cache<…>` | `Value` not constrained to `Sendable` | Inventory count |
| `CacheNSCacheDelegate` | `NSObject` + `NSCacheDelegate` | `audit_unchecked_sendable_ci_holds.sh` (T-295) |

Reducing **18 → 17** requires constraining `Value: Sendable` (or a redesigned storage protocol) plus macOS CI proof — not a rename-only change.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Cache` domain row
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-009
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)