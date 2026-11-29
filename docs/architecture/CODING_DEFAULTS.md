# Coding format defaults (SSOT)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md).

| Symbol | Owner | Default |
| --- | --- | --- |
| `defaultEncodeAsString` | `CodingFormatStyleDefaults` | `false` |

`DecimalCodingFormatStyle.defaultEncodeAsString` and `DoubleCodingFormatStyle.defaultEncodeAsString` forward to the same storage.

Enforced by `audit_coding_defaults.sh`.