# ADR 0008: Product gates index

## Status

Accepted (PR #153, T-111).

## Context

Some architectural cleanups need product confirmation (breaking API, test default behavior, or user-visible formatting). Scattered notes in `TASK_POOL.md` were easy to miss; agents re-litigated the same gates each round.

## Decision

1. **`PRODUCT_GATES.md`** is the canonical index of pending and recently resolved product gates (P-00x IDs).
2. Each gate links to a **topic SSOT** (`ADDRESS_SEARCH_CLIENT.md`, `DATE_LEGACY_FORMAT.md`, `APP_PHASE_CLIENT.md`, …).
3. **`audit_product_gates.sh`** enforces index ↔ SSOT parity and that each gate doc’s **Enforcement** section cites the audits that guard it (T-167–T-168).
4. Topic SSOT docs: `ADDRESS_SEARCH_CLIENT.md` (P-001 resolved; **P-005** delegate — **T-676**; migration [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](../ADDRESS_SEARCH_OBSERVE_MIGRATION.md); code prep **T-733**/**T-737**), `DATE_LEGACY_FORMAT.md` (P-002), `APP_PHASE_CLIENT.md` (P-003), `PUSH_NOTIFICATIONS_CLIENT.md` (**P-004** — **T-672**).
5. Closing a gate requires updating the index, the topic SSOT, and any allowlists (e.g. `audit_dependency_keys.sh` for P-003).

## Consequences

- Agents check `PRODUCT_GATES.md` before large migrations blocked on product input.
- Resolved gates stay listed briefly with SSOT links for migration archaeology (e.g. P-001).
- **`@unchecked Sendable` budget (T-439):** pending **P-002**–**P-005** may block lowering the count — delegate removal **P-004** / **P-005** (**T-672**, **T-676**); [PRODUCT_GATES.md](../PRODUCT_GATES.md) (**T-446**; mesh **T-589**); mesh: [UNCHECKED_SENDABLE_SSOT_MESH.md](../UNCHECKED_SENDABLE_SSOT_MESH.md).