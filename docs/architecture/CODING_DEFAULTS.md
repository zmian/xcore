# Coding format defaults (SSOT)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md).

| Symbol | Owner | Default |
| --- | --- | --- |
| `defaultEncodeAsString` | `CodingFormatStyleDefaults` | `false` |

`DecimalCodingFormatStyle.defaultEncodeAsString` and `DoubleCodingFormatStyle.defaultEncodeAsString` forward to the same storage.

Enforced by `audit_coding_defaults.sh`.

Custom string/date formats: prefer `.string` / `.date` (`CodingFormatStyle+StringMap.swift`, `CodingFormatStyle+Date.swift`). Removed `FormatterCodingFormatStyle` (**T-635**) — [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md).

## JSON instantiation allowlist (T-348)

Production `JSONEncoder()` / `JSONDecoder()` calls must stay on these allowlisted sites (enforced by `audit_coding_defaults.sh`):

| Call | Allowlisted file | Role |
| --- | --- | --- |
| `JSONEncoder()` | `Pond+CodableStorage.swift` | Pond persistence encode (ADR [0011](./adr/0011-pond-codable-storage.md); variant files forbidden — T-346) |
| `JSONDecoder()` | `Pond+CodableStorage.swift` | Pond persistence decode |
| `JSONDecoder()` | `StringConverter.swift` | Default decoder for string-backed Codable helpers |

Callers that need custom strategies pass an injected `JSONDecoder?` (e.g. feature-flag decoding) instead of adding new `JSONDecoder()` sites.