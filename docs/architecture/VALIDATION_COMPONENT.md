# Validation component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Swift/Components/Validation/` — `ValidationRule` builders and operators (T-298).

| Artifact | Role |
| --- | --- |
| `ValidationRule.swift` | Core rule type and `validate` API |
| `ValidationRule+Rules.swift` | Factory rules; `RegexValidationPattern` holder (E-005) |
| `ValidationRule+Operators.swift` | Composition (`&&`, `||`, `!`) |
| `Tests/XcoreTests/ValidationRuleTests.swift` | Rule behavior |

## `RegexValidationPattern` (E-005)

`ValidationRule.regex(_ pattern: Regex<Output>)` stores the regex in a private `RegexValidationPattern` final class marked `@unchecked Sendable` because **`Regex<Output>` is not `Sendable`** on macOS CI when captured inside the rule’s `@Sendable` validation closure (revert T-121).

**Do not** delete the holder and capture `Regex` directly — enforced by `audit_unchecked_sendable_ci_holds.sh`.

Budget reduction requires a Swift/stdlib change or a redesigned rule API (e.g. pattern `String` only, or opaque sendable token) plus macOS CI proof.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Validation` domain row
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-005
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)