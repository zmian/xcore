# Concurrency component

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `Swift/Components/Concurrency/` — async sequence helpers (T-318).

| Artifact | Role |
| --- | --- |
| `AsyncValueStream.swift` / `AsyncCurrentValueStream.swift` | Bridging async streams |
| `AsyncPassthroughStream.swift` | Passthrough async events |
| `AsyncSequence+*.swift` | Collection conveniences |
| `Tests/.../Async*StreamTests.swift` | Single-consumer stream rules ([TEST_CI_POLICY.md](./TEST_CI_POLICY.md) T-053) |

## Rules

- Package budget: **0** `nonisolated(unsafe)` ([CONCURRENCY_INVENTORY.md](./CONCURRENCY_INVENTORY.md)).
- Prefer structured concurrency in tests; one consumer per hot `AsyncStream` unless documented.
- Cross-domain cache + app phase: `SessionAwareCache` lives under **Cache** ([CACHE_COMPONENT.md](./CACHE_COMPONENT.md)), not this folder.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Concurrency` row