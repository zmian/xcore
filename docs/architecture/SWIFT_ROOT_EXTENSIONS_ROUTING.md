# Swift root extensions (routing)

Router: [SWIFT_EXTENSIONS_SSOT_MESH.md](./SWIFT_EXTENSIONS_SSOT_MESH.md). Catalog of **24** root files under `Swift/Extensions/*.swift` (T-329).

## Collections & sequences

`Array+Extensions`, `Collection+Extensions`, `Collection+Safe`, `Collection+Sort`, `Dictionary+Extensions`, `Range+Extensions`, `CaseIterable+Extensions`, `OptionSet+Extensions`

## Concurrency & isolation

`MainActor+Extensions`, `Mutex+Extensions`

## System & storage

`Bundle+Extensions`, `ProcessInfo+Extensions`, `Locale+Extensions`, `Logger+Extensions`, `KeychainAccess+Extensions`, `HTTPCookieStorage+Extensions`, `UUID`

## Types & errors

`Bool+Extensions`, `Optional+Extensions`, `Result+Extensions`, `Error+Extensions`, `Data+Extensions`, `CharacterSet+Extensions`, `Geometry+Extensions`

## Rules

- Grouped domain APIs belong in **folders** (`String/`, `URL/`, …) with mesh docs — not new root files when a folder already exists.
- Foundation helpers overlap [HELPERS_INDEX.md](./HELPERS_INDEX.md); extensions stay pure stdlib/Foundation augmentation.

## Related

- [EXTENSIONS_INDEX.md](./EXTENSIONS_INDEX.md)