# ADR 0007: `@unchecked Sendable` inventory

## Status

Accepted (PR #153).

## Context

After eliminating `nonisolated(unsafe)` (ADR 0006), remaining concurrency erasure uses `@unchecked Sendable` on classes, structs, and conditional conformances. Without a catalog, agents reintroduce ad hoc patterns.

## Decision

1. **Inventory:** `UNCHECKED_SENDABLE_INVENTORY.md` lists every `@unchecked Sendable` site in `Sources/Xcore` with a one-line role; `audit_unchecked_sendable_inventory.sh` keeps the total in sync. **Site buckets (T-439):** **2** `Swift/Dependencies/` (`audit_dependency_unchecked_sendable_sites.sh`, **T-422**; delegates only post **T-627** E-011), **5** sendable primitives (`audit_sendable_primitives_sites.sh`, **T-425**), **2** component annotations (call-site spikes **T-400–T-415**; **E-006 closed T-633**; **E-010 closed T-635**; **E-005 closed T-637**; **E-001 closed T-639**; **E-002 closed T-641**; **E-002b closed T-643** — remaining **Cache** **E-009**). Package total **9** (**2+5+2**). **Mesh:** `UNCHECKED_SENDABLE_SSOT_MESH.md` maps each annotation to layer SSOT (T-307).
2. **Budget:** New annotations require updating the inventory and `GOVERNANCE_METRICS.md` in the same change.
3. **Preference order:** (a) make the type properly `Sendable`, (b) `LockIsolated` storage on a `Sendable` façade, (c) `ReferenceBox` / `MutableReferenceBox` / `Weak` for conditional cases, (d) `@unchecked Sendable` only when Foundation/UIKit types or legacy closure storage block (a)–(c). See ADR 0009 when macOS CI disproves (a)–(b) for specific sites.
4. **Ban:** Do not pair `@unchecked Sendable` with `nonisolated(unsafe)` mutable fields.

## Consequences

- `GOVERNANCE_METRICS` and `REGISTRY_CATALOG` include the unchecked count alongside concurrency and `#warning` budgets.
- Reduction rounds update the inventory downward; increases are reviewed like public API growth.
- **Product gates** **P-002** / **P-003** may block lowering the budget — [PRODUCT_GATES.md](../PRODUCT_GATES.md) (**T-446**; doc mesh **T-587–T-589**).