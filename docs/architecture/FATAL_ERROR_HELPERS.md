# Fatal errors and debug traps (helpers)

Router: [FOUNDATION_INDEXES.md](./FOUNDATION_INDEXES.md). SSOT for when to use `FatalReason` vs typed errors (T-333).

| Mechanism | Location | Use when |
| --- | --- | --- |
| `fatalError(because: FatalReason, …)` | `FatalReason.swift` | Exhaustive `switch` on framework enums (`unknownCaseDetected`) |
| `PondError.saveFailure` | `PondError.swift` | Pond `set` could not persist a value ([POND_STORAGE.md](./POND_STORAGE.md)) |
| Raw `fatalError()` in `@ViewBuilder` | SwiftUI components | Unreachable placeholder closures in type-erased previews only |
| `Pond.debugTrapOnSaveErrorIfNeeded` | `Pond+CodableStorage.swift` | DEBUG + debugger attached after a thrown storage error (internal) |
| `Pond.applyWriteTrappingSaveErrors` | `Pond+CodableStorage.swift` | UserDefaults / Keychain `set` (T-343) |

## Rules

- Prefer **`throw PondError.saveFailure`** for Pond save-path failures — not duplicate debug strings in variants.
- Do not add new raw `fatalError("…")` strings for enum exhaustiveness; extend `FatalReason`.
- Production Pond paths rethrow after optional DEBUG trap (UserDefaults / Keychain pattern).

## Related

- [HELPERS_INDEX.md](./HELPERS_INDEX.md) — `FatalReason.swift`
- [adr/0011-pond-codable-storage.md](./adr/0011-pond-codable-storage.md) — `Pond.debugTrapOnSaveErrorIfNeeded` lives in `Pond+CodableStorage.swift`