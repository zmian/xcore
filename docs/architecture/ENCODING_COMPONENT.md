# Encoding component

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `Swift/Components/Encoding/` — hex, Base64, crypto helpers (T-318).

| Artifact | Role |
| --- | --- |
| `Encoding+Hex.swift` / `Encoding+Base64.swift` | Data/string encoding |
| `Crypt.swift` / `Cryptography.swift` | Digest and crypto utilities |

## Rules

- Prefer Foundation and CryptoKit in this folder; do not duplicate hex/Base64 in feature domains.
- JSON/codable policy: [CODING_DEFAULTS.md](./CODING_DEFAULTS.md), [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md).

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Encoding` row