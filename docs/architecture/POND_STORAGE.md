# Pond storage (`@Dependency(\.pond)`)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for the **Pond** dependency and its deliberate placement outside `Swift/Dependencies/` (ADR 0003). Codable paths: [adr/0011-pond-codable-storage.md](./adr/0011-pond-codable-storage.md). Package `@unchecked` budget **15** (**T-439** **2+5+8**); **2** of **8** component sites (**T-415**).

## Placement

| Item | Location |
| --- | --- |
| `Pond` type + `DependencyKey` | `Sources/Xcore/SwiftUI/Components/Pond/Pond.swift` |
| Dependency key | `pond` ([DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md)) |
| Tests | `Tests/XcoreTests/PondTests.swift` ([DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md); `@Suite(.serialized)`) |

Only this file may define a production `DependencyKey` outside `Swift/Dependencies/` — enforced by `audit_module_placement.sh`.

## Clients using Pond

Do not add `extension Pond` on `*+Live.swift`. Use a folder-local storage helper — canonical example: [SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md).

## Product debt (not a product gate)

**Pond → Point-Free [Shared](https://github.com/pointfreeco/swift-sharing)** is tracked as large, deliberate migration debt ([ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md)). Pond remains canonical until product approves replacement. Agents must not start a Shared migration in passing; expand audits/docs only unless explicitly tasked.

## `@unchecked Sendable` (concurrency)

Pond backs several persistence variants; two public surfaces erase Sendable for Foundation/Security types.

| Site | File | Reason | CI |
| --- | --- | --- | --- |
| `UserDefaultsPond` | `Pond+UserDefaults.swift` | Owns `UserDefaults` (not `Sendable` on macOS CI) | **E-002** (`ci_holds`) |
| `PondKey.Storage` | `PondKey.swift` | `keychain(policy:)` carries `AuthenticationPolicy` | Inventory; Shared migration may redesign |

**E-002:** Plain `Sendable` on `UserDefaultsPond` reverted (T-115). Do not retry without Pond→Shared or a sendable storage protocol.

Reduction for `Storage` enum is tied to [product debt](#product-debt-not-a-product-gate) (Point-Free Shared), not a one-line annotation change.

## Call-site inventory (T-415 / E-002 spike)

`audit_pond_userdefaults_call_sites.sh` budgets **1** production `UserDefaultsPond(` outside `Pond+UserDefaults.swift` (`Pond+Composite.swift`). Tests may construct additional instances (`PondTests.swift`).

| Site | Role |
| --- | --- |
| `Pond+Composite.swift` | Wired composite variant factory |
| `PondKey.Storage` | Keychain policy path (inventory; **T-305** `ci_holds`) |

### Reduction options

1. **Pond → Shared migration** — product debt; not agent-initiated ([ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md)).
2. **Sendable storage protocol** — new variant behind `@unchecked` until callers migrate.
3. **Keep E-002 hold** — no plain `Sendable` on `UserDefaultsPond` (T-115).

## Canonical Codable read/write

**SSOT:** `Pond+CodableStorage.swift` — types `PondCodableStorage`, `PondCodableWrite`.

| API | Role |
| --- | --- |
| `writePayload` | Classifies `set` into remove / data / string / json (T-334) |
| `applyWrite` | Applies `writePayload` through backend hooks (T-341) |
| `applyWriteTrappingSaveErrors` | `applyWrite` + DEBUG save trap (UserDefaults / Keychain) (T-343) |
| `readValue` | Shared decode after backend fetch (T-335) |
| `storesDataDirectly` | `Data` / `Data?` direct fetch guard (T-338) |

Failures use **`PondError.saveFailure`** on write — [FATAL_ERROR_HELPERS.md](./FATAL_ERROR_HELPERS.md). ADR: [0011](./adr/0011-pond-codable-storage.md).

## Variant file contract (T-345)

Persisting variants (`Pond+InMemory`, `Pond+UserDefaults`, `Pond+Keychain`) are **thin backends** — enforced by `audit_registry_catalog.sh`.

| Variant | `get` | `set` |
| --- | --- | --- |
| InMemory | Fetch entry → `PondCodableStorage.readValue` | `PondCodableStorage.applyWrite` |
| UserDefaults / Keychain | Fetch `Data?` + `String?` → `readValue` | `Pond.applyWriteTrappingSaveErrors` |

**Forbidden** in `Variants/*.swift`: `writePayload`, `storesDataDirectly`, `is Data.Type`, `JSONEncoder` / `JSONDecoder`, `debugTrapOnSaveErrorIfNeeded`.

## Enforcement

- `audit_registry_catalog.sh` — SSOT file + variant contract (T-334–T-346).
- `audit_coding_defaults.sh` — package `JSONEncoder()` allowlist is `Pond+CodableStorage.swift` only (T-348).
- `audit_module_placement.sh` — single Pond `DependencyKey` allowlist.
- `DEPENDENCY_CLIENT_TESTS.md` — `pond` test path.
- `audit_pond_userdefaults_call_sites.sh` — **E-002** production `UserDefaultsPond(` budget (**T-415**).
- `audit_unchecked_sendable_ci_holds.sh` — **E-002** `UserDefaultsPond`; **T-305** `PondKey.Storage`.