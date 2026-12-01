# Formatter coding format style (removed)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for removed formatter bridge (**T-635**). Package `@unchecked` budget **7** (**T-439** **1+5+1**). **T-635** removed `FormatterCodingFormatStyle` and `DecodingFormatStyle.formatter` / `EncodingFormatStyle.formatter` — budget **14→13** at closure. **E-010 closed**; do not reintroduce `LockIsolated<Formatter>` or a new `@unchecked` `Formatter` holder ([UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md)).

| Artifact | Role |
| --- | --- |
| `CodingFormatStyle+StringMap.swift` | Sendable `.string` encode/decode closures (replacement for custom formats) |
| `CodingFormatStyle+Date.swift` | Sendable ISO8601 / `Date.FormatStyle` defaults |
| `Tests/.../CodingFormatStyleTests.swift` | European `dd-MM-yyyy` via `.string` closures (**T-635**); no `format: .formatter(…)` |

## Migration (T-635)

- **Production:** there were **0** in-package `format: .formatter(…)` sites; removal is not a migration burden inside Xcore.
- **Tests:** `CodingFormatStyleTests.formatter` uses `@Sendable` closures that allocate `DateFormatter` per call inside the closure (not stored on a `CodingFormatStyle` value).
- **External callers:** use `.string` / `.date` / numeric SSOT in [CODING_DEFAULTS.md](./CODING_DEFAULTS.md). Restoring Foundation `Formatter` bridging requires a **new** Sendable-safe design and macOS CI proof — not E-010 `LockIsolated<Formatter>`.

## Enforcement

`audit_formatter_coding_call_sites.sh` — **0** `format: .formatter(…)` in `Sources/` and `Tests/`; `CodingFormatStyle+Formatter.swift` must stay absent; doc cites **T-635**, **E-010**, **String map**.

## macOS CI (T-636)

macOS green **`eeb86b22`** ([run 46557974088](https://github.com/zmian/xcore/actions/runs/46557974088)).

Package-wide reduction budget **7→6** — [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1** (**P-005**).

## Related

- [EXTENSIONS_INDEX.md](./EXTENSIONS_INDEX.md) — Codable format-style domain
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md) — E-010 **Done T-635**/**T-636**
- [CODING_DEFAULTS.md](./CODING_DEFAULTS.md)