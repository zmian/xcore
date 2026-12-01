# Legacy date formatting (P-002)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Date.LegacyFormatStyle` until product confirms removal.

## Why it exists

`Date.Formatted.Style.dateTime` with `doesRelativeDateFormatting: true` and a **non-omitted time** still needs `DateFormatter`-style relative phrasing (e.g. “Today at 9:41 AM”). Swift’s `Date.FormatStyle` does not cover that combination; `Date+Formatted.swift` routes that path through `.legacy`.

## Canonical usage in Xcore

| Location | Role |
| --- | --- |
| `Date+Formatted.swift` | Single production call: relative `dateTime` + time component |
| `Date+LegacyFormatStyle.swift` | Implementation (marked for eventual deletion in-source); `FormatterCache` via shared `Date._cache` (**T-662**) |

**Budget:** **1** `.legacy` formatting call site in `Sources/Xcore` outside `Date+LegacyFormatStyle.swift`.

## Enforcement

- `audit_date_legacy_format.sh` — budgeted `.legacy` call sites + canonical `Date+Formatted.swift` path.
- `audit_product_gates.sh` — `PRODUCT_GATES.md` P-002 row links this doc.

## Product gate (P-002)

Removal is allowed only when:

1. No downstream apps rely on `.legacy` or `Date.LegacyFormatStyle` directly.
2. The relative+time path is replaced with a Foundation API that matches output, or a behavior change is accepted.
3. `Date+LegacyFormatStyle.swift` is deleted and `ENTROPY_INVENTORY` + this doc are updated.

## Sendable coupling (P-002)

While `.legacy` remains, **P-002** blocks deleting this API only. Production `Cache<…>` call sites are **0** (**T-652** `FormatterCache`, **T-654** `ImageMemoryCache`). Package `@unchecked` budget stays **7** (**T-439** **1+5+1**); **Cache** class **`Value: Sendable`** **T-655**; **`@unchecked`** class **T-658** (E-009e); **P-002** is legacy API removal only. Index: [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-446**; doc mesh **T-589**); [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md); [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) (E-009).

## Related

- [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md) — modern vs legacy formatting row
- [TASK_POOL.md](./TASK_POOL.md) — **P-002**; **T-585** budget SSOT closure