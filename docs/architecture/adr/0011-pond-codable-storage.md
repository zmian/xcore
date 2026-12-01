# ADR 0011: Pond Codable read/write SSOT

## Status

Accepted (PR #153, T-334–T-346).

## Context

`InMemoryPond`, `UserDefaultsPond`, and `KeychainPond` each duplicated the same `get`/`set` branching (`Data` vs `StringConverter` vs `JSONEncoder`/`JSONDecoder`). Divergent DEBUG `fatalError` strings and save-failure paths increased agent edit risk. Pond remains the intentional ADR 0003 exception for `DependencyKey` placement ([POND_STORAGE.md](../POND_STORAGE.md)).

## Decision

1. **Single module:** `Pond+CodableStorage.swift` defines `writePayload`, `applyWrite`, `readValue`, and `storesDataDirectly` — the only Codable encode/decode branch logic for the three persisting variants (T-338, T-341).
2. **Thin backends:** Variants fetch or store raw `Data` / `String` / remove only via `applyWrite` / `readValue`; they do not call `storesDataDirectly`, switch on `PondCodableWrite`, or call `JSONEncoder` / `JSONDecoder` directly (T-342, T-346).
3. **Debug traps:** `Pond.applyWriteTrappingSaveErrors` wraps `applyWrite` + `debugTrapOnSaveErrorIfNeeded` (T-343); variants must not call the trap helper directly ([FATAL_ERROR_HELPERS.md](../FATAL_ERROR_HELPERS.md)).
4. **Variant contract:** [POND_STORAGE.md](../POND_STORAGE.md) § Variant file contract tables required `get`/`set` delegates and forbidden APIs (T-345).
5. **Enforcement:** `audit_registry_catalog.sh` requires SSOT usage on all three persisting variants, forbids `JSONEncoder` / `JSONDecoder` in `Variants/*.swift`, and keeps governance mesh docs on task range T-334–T-346 (T-347).

## Consequences

- New Pond persistence variants must use `PondCodableStorage` for Codable paths or extend it with an ADR amendment.
- Pond → Point-Free Shared migration (product debt) may replace variants but should preserve or replace this SSOT explicitly.
- Package `JSONEncoder()` is allowlisted to this module only (T-348, [CODING_DEFAULTS.md](../CODING_DEFAULTS.md)).
- Related: ADR 0003 Pond placement; E-002 `UserDefaultsPond` Sendable hold.