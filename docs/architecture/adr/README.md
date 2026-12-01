# Architecture decision records

| ADR | Title |
| --- | --- |
| [0001](./0001-dependency-client-registration.md) | Dependency client registration + registry |
| [0002](./0002-dependency-client-template.md) | Struct clients + `EventsClient` event hub (not ADR 0004 lists) |
| [0003](./0003-module-boundaries.md) | Module placement and unimplemented copy |
| [0004](./0004-composite-registration.md) | Composite provider/fetcher dedupe (not `EventsClient`) |
| [0005](./0005-metadata-and-theme-globals.md) | Metadata, theme, layout SSOT |
| [0006](./0006-concurrency-and-associated-keys.md) | Zero `nonisolated(unsafe)`; LockIsolated; UInt8 associated keys |
| [0007](./0007-unchecked-sendable-inventory.md) | `@unchecked Sendable` inventory + preference order |
| [0008](./0008-product-gates-index.md) | `PRODUCT_GATES.md` index + audits; Sendable **T-446** |
| [0009](./0009-unchecked-sendable-ci-holds.md) | macOS CI-proven `@unchecked` holds + `UNCHECKED_SENDABLE_CI_EVIDENCE.md` |
| [0010](./0010-platform-live-delegates.md) | Platform `*+LiveDelegate.swift`; E-007 `*+LiveEngine.swift` (**T-611**–**T-616**); E-011 **T-627**; **T-597**–**T-601** |
| [0011](./0011-pond-codable-storage.md) | Pond Codable SSOT (`applyWrite` / `readValue` / trap wrapper / variant contract) (T-334–T-346) |
| [0012](./0012-sendable-event-payloads.md) | Sendable event payloads — dependency track closed **T-550** / **T-555** (T-544) |
| [0013](./0013-host-notification-center-delegate.md) | Host-owned notification center delegate — **P-004** closed (**T-717**); **8→7** |
| [0014](./0014-address-search-without-completer.md) | Drop `MKLocalSearchCompleter` delegate — **P-005** proposed (**T-676**); prep **T-733**/**T-737**; **7→6** rank **1** |

Add a new ADR when introducing cross-cutting rules agents must not rediscover.

**ADR 0002 vs 0004:** lifecycle pub/sub → [0002](./0002-dependency-client-template.md) + [EVENTS_CLIENT.md](../EVENTS_CLIENT.md). Provider/fetcher id lists → [0004](./0004-composite-registration.md) + [COMPOSITE_REGISTRATION.md](../COMPOSITE_REGISTRATION.md). Agent mesh **T-366–T-391** — [REGISTRY_CATALOG.md](../REGISTRY_CATALOG.md).