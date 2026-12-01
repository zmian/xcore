# Formatter coding format style

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `FormatterCodingFormatStyle` in `Swift/Extensions/Codable/FormatStyle/CodingFormatStyle+Formatter.swift` (T-301). Package `@unchecked` budget **15** (**T-439** **2+5+8**); **1** of **8** component sites (**T-404**).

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

## Call-site inventory (T-404 / E-010 spike)

`audit_formatter_coding_call_sites.sh` budgets **0** production `format: .formatter(…)` uses and **2** test sites in `CodingFormatStyleTests.swift`.

| Scope | Sites | Notes |
| --- | --- | --- |
| `Sources/Xcore` | **0** | Public API surface only; no in-package production wiring |
| `CodingFormatStyleTests.swift` | **2** | `DateFormatter` round-trip (tests) |

### Reduction options (do not retry E-010 `LockIsolated<Formatter>`)

1. **Sendable formatter protocol** — new coding bridge over `Sendable` formatters only; migrate tests; remove or narrow `FormatterCodingFormatStyle`.
2. **String-only coding path** — callers pass pattern/locale SSOT instead of `Formatter` instances (see [CODING_DEFAULTS.md](./CODING_DEFAULTS.md)).
3. **Keep `@unchecked` + document** — budget unchanged until a breaking API change is approved and macOS CI proves removal/replace.

Agent order: prefer `CodingFormatStyle` numeric/string SSOT defaults for new code; use `.formatter` only in tests until a redesign lands.

## Related

- [EXTENSIONS_INDEX.md](./EXTENSIONS_INDEX.md) — `Codable/` domain
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-010
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)