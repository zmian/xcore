# Pond storage (`@Dependency(\.pond)`)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for the **Pond** dependency and its deliberate placement outside `Swift/Dependencies/` (ADR 0003). Codable paths: [adr/0011-pond-codable-storage.md](./adr/0011-pond-codable-storage.md). Package `@unchecked` budget **7** (**T-439** **1+5+1**); **0** of **3** component `@unchecked` sites in this folder (**E-002** / **E-002b** closed).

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

## Sendable (concurrency)

**E-002 (closed T-641):** `UserDefaultsPond` stores optional `suiteName: String?` and resolves `UserDefaults` per call — plain `Sendable`. **Breaking:** use `init(suiteName:)` / `.userDefaults(suiteName:)` instead of `init(_: UserDefaults)`. macOS green **`fd6a24b3`** ([run 46564451156](https://github.com/zmian/xcore/actions/runs/46564451156)) — **T-642**.

**E-002b (closed T-643):** `PondKey.Storage` is plain `Sendable`. `KeychainAuthenticationPolicy` stores KeychainAccess policy `rawValue` — **breaking** `keychain(policy: KeychainAuthenticationPolicy)`; use `Storage.keychain(authenticationPolicy:)` for `AuthenticationPolicy` values. macOS green **`a23354bd`** ([run 46566820618](https://github.com/zmian/xcore/actions/runs/46566820618)) — **T-644**.

Do not store `UserDefaults` on `UserDefaultsPond` or `AuthenticationPolicy` on `Storage` (`audit_unchecked_sendable_ci_holds.sh`).

## Call-site inventory (T-415 / **T-641** E-002 closed)

`audit_pond_userdefaults_call_sites.sh` budgets **1** production `UserDefaultsPond(` outside `Pond+UserDefaults.swift` (`Pond+Composite.swift`). Tests may construct additional instances (`PondTests.swift`).

| Site | Role |
| --- | --- |
| `Pond+Composite.swift` | Wired composite variant factory |

### Further reductions

Package-wide reduction budget **7→6** — [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1** (**P-005**); Pond folder has **0** remaining `@unchecked` sites.

**Pond → Shared migration** — product debt; not agent-initiated ([ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md)).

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
- `audit_unchecked_sendable_ci_holds.sh` — **E-002** / **E-002b** Pond Sendable tokens.