# Validation component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Swift/Components/Validation/` — `ValidationRule` builders and operators (T-298). Package `@unchecked` budget **7** (**T-439** **1+5+1**); **E-005 closed T-637** (no component `@unchecked` in this folder).

| Artifact | Role |
| --- | --- |
| `ValidationRule.swift` | Core rule type and `validate` API |
| `ValidationRule+Rules.swift` | Factory rules (`regex(String)` only post **T-637**) |
| `ValidationRule+Operators.swift` | Composition (`&&`, `||`, `!`) |
| `Tests/XcoreTests/ValidationRuleTests.swift` | Rule behavior |

## E-005 resolved (T-637)

**Removed** public `ValidationRule.regex(_ pattern: Regex<Output>)` and `RegexValidationPattern`. In-package usage was **0**; production rules use `regex(String)` only (**2** sites in `AddressSearchClient+Live.swift`).

Do **not** reintroduce `RegexValidationPattern` or typed-regex overload — `audit_unchecked_sendable_ci_holds.sh`, `audit_validation_regex_call_sites.sh`.

macOS green **`ab22bd76`** ([run 46562412760](https://github.com/zmian/xcore/actions/runs/46562412760)) — **T-640** (package). Package-wide reduction **7→6** is on dependency **P-005** or other component spikes (T-717).

## Call-site inventory (T-402)

`audit_validation_regex_call_sites.sh` budgets **2** `ValidationRule<String>.regex("…")` sites and forbids `RegexValidationPattern` / `regex(Regex)`.

| API | Call sites | Notes |
| --- | --- | --- |
| `regex(_ pattern: String)` | **2** (`AddressSearchClient+Live.swift`) | Sendable closures only |
| `regex(Regex<Output>)` | **removed T-637** | Breaking; use `regex(String)` |

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Validation` domain row
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-005 history
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md) — E-005 **Done T-637**