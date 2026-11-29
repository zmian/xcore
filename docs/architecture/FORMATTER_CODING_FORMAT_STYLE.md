# Formatter coding format style

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `FormatterCodingFormatStyle` in `Swift/Extensions/Codable/FormatStyle/CodingFormatStyle+Formatter.swift` (T-301).

| Artifact | Role |
| --- | --- |
| `CodingFormatStyle+Formatter.swift` | `FormatterCodingFormatStyle<Output>` encode/decode via `Formatter` |
| `DecodingFormatStyle.formatter` / `EncodingFormatStyle.formatter` | Public factory entry points |
| `Tests/.../CodingFormatStyleTests.swift` | `formatter()` round-trip |

## Why `@unchecked Sendable` (E-010)

The style **owns a `Formatter`**, which Foundation does not model as `Sendable`. The type is used as a `CodingFormatStyle` conforming value in generic `@Sendable` coding paths.

**Attempted:** `LockIsolated<Formatter>` (T-255) — reverted on macOS CI because `Output` crossing `withValue` from `@Sendable` contexts still failed (`f9df3b6d`).

**Do not** reintroduce `LockIsolated<Formatter>` without a new evidence row and green macOS CI.

Numeric JSON defaults remain in [CODING_DEFAULTS.md](./CODING_DEFAULTS.md); this doc covers only the Formatter bridge.

## Related

- [EXTENSIONS_INDEX.md](./EXTENSIONS_INDEX.md) — `Codable/` domain
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-010
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)