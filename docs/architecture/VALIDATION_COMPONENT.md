# Validation component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Swift/Components/Validation/` — `ValidationRule` builders and operators (T-298). Package `@unchecked` budget **13** (**T-439** **2+5+6**); **1** of **6** component sites (**T-402**).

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

## Call-site inventory (T-402 / E-005 spike)

`audit_validation_regex_call_sites.sh` budgets **2** in-package `ValidationRule<String>.regex("…")` uses and **0** call sites of `regex(_ pattern: Regex<Output>)` outside `ValidationRule+Rules.swift`.

| API | Call sites | Notes |
| --- | --- | --- |
| `regex(_ pattern: String)` | **2** (`AddressSearchClient+Live.swift`) | No `@unchecked` holder |
| `regex(_ pattern: Regex<Output>)` | **0** in `Sources/Xcore` | Holder required while API stays public (E-005) |
| `RegexValidationPattern` | Definition only | `audit_unchecked_sendable_ci_holds.sh` |

### Reduction options (do not delete holder while typed API remains)

1. **Remove `regex(Regex<Output>)` overload** — drops `RegexValidationPattern`; budget **13→12** when dropping `RegexValidationPattern` with no downstream consumers; breaking public API; requires green macOS CI (inverse of E-005 revert pattern — prove removal, not direct capture).
2. **Keep typed API; add `@available` deprecation** — budget unchanged until removal ships.
3. **Opaque sendable token** — new type erasing `Regex` behind module-internal storage; new design + CI only (do not retry T-116 delete without API plan).

Agent order: string overload for new rules; treat typed overload as legacy until a removal ADR or semver gate.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Validation` domain row
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-005
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)