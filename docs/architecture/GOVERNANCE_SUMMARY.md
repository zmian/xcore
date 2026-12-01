# Xcore architecture governance (agent quick start)

**Branch / PR:** ongoing on `cursor/architecture-governance-825b` ([#153](https://github.com/zmian/xcore/pull/153)).

## Before you edit

1. Read [ADR 0002](./adr/0002-dependency-client-template.md) when adding `@Dependency` clients.
2. Run `make audit-architecture` (**44** Linux-safe checks; see `AUDIT_INDEX.md`) before push.
3. Headline budgets: [GOVERNANCE_METRICS.md](./GOVERNANCE_METRICS.md).
4. Catalog of registries and inventories: [REGISTRY_CATALOG.md](./REGISTRY_CATALOG.md) (ADR **0002 vs 0004** routing — mesh **T-366–T-391**). Placement router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Mesh index: [GOVERNANCE_SSOT_MESHES.md](./GOVERNANCE_SSOT_MESHES.md). Composite dedupe policy: **T-349–T-354**.
5. Update [TASK_POOL.md](./TASK_POOL.md) for pending product decisions; do not block on them.
6. Post-placement **code** track: [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md) (budget **7** = **1+5+1** per [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) **T-439**; **E-009** **T-658**; **T-660**; **Component spike queue T-632** — **E-006 closed T-633**; **E-010 closed T-635**; **E-005 closed T-637**; **E-001 closed T-639**; **E-002 closed T-641**; **E-002b closed T-643**; component spikes **T-400–T-415** closed; site inventories **T-422** / **T-425**; delegate doc mesh **closed T-578–T-584** (**T-583** catalog audit; **T-584** live wiring); `+LiveDelegate` **closed T-597–T-606**; E-007 **`+LiveEngine`** **closed T-611–T-619**; E-011 **closed T-627**; dependency **1** site (**T-717**); pending gate doc mesh **closed T-587–T-594** (**T-595** macOS **`22860fdc`**); **P-002** budget **T-585**; **P-003** **T-588**; macOS CI + [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) holds). **T-446** product/Sendable doc mesh **closed** (**T-492**); index [PRODUCT_GATES.md](./PRODUCT_GATES.md). Doc mesh: [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md). Live `.live` wiring: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md). Dependency Sendable hub: [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md). Primitives: [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md). Per-key live router: [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md) → [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) · [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md) (**P-005**), [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md), [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md), [SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md), [REQUEST_REVIEW_CLIENT.md](./REQUEST_REVIEW_CLIENT.md), [HAPTIC_FEEDBACK_CLIENT.md](./HAPTIC_FEEDBACK_CLIENT.md), [STATELESS_LIVE_DEPENDENCY_CLIENTS.md](./STATELESS_LIVE_DEPENDENCY_CLIENTS.md) (E-013).

## Single source of truth

Production dependency keys: [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (14 keys; live wiring table + [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md) + [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md)).  
Per-key tests: [DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md) (14 paths; `audit_dependency_client_tests.sh`). Supplemental: [DEPENDENCY_SUPPLEMENTAL_TESTS.md](./DEPENDENCY_SUPPLEMENTAL_TESTS.md). Event hub: [EVENTS_CLIENT.md](./EVENTS_CLIENT.md). Root inline clients: [ROOT_DEPENDENCY_CLIENTS.md](./ROOT_DEPENDENCY_CLIENTS.md). Host-wired: [HOST_WIRED_DEPENDENCY_CLIENTS.md](./HOST_WIRED_DEPENDENCY_CLIENTS.md). Pond: [POND_STORAGE.md](./POND_STORAGE.md).  
Product gates index: [PRODUCT_GATES.md](./PRODUCT_GATES.md) (P-002–**P-005**; P-001 resolved; **T-439** Sendable coupling **T-446**).  
Layout hubs: [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md) · [EXTENSION_INDEXES.md](./EXTENSION_INDEXES.md) · [FOUNDATION_INDEXES.md](./FOUNDATION_INDEXES.md). Component domain map: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md) (SwiftUI **21/21** domains + [SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md](./SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md)). Extension meshes (all layers): [EXTENSION_SSOT_MESHES.md](./EXTENSION_SSOT_MESHES.md). Concurrency/composite meshes: [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md), [COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md). Extensions: [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md); primitives: [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md). Pond: [POND_STORAGE.md](./POND_STORAGE.md). Cocoa supporting: [COCOA_SUPPORTING_INDEX.md](./COCOA_SUPPORTING_INDEX.md). CI tests: [TEST_CI_POLICY.md](./TEST_CI_POLICY.md) (5 runtime skips, **7** serialized suites; [GOVERNANCE_METRICS.md](./GOVERNANCE_METRICS.md)).

## Rules enforced in CI

| Rule | ADR |
| --- | --- |
| Dependency live layout: subfolder `+Live`, root inline `live`, host-wired `liveValue: .unimplemented` | 0002 + `audit_dependency_layout.sh` + `DEPENDENCY_REGISTRY.md` § Live wiring |
| Dependency client tests: every registry key has on-disk tests | `DEPENDENCY_CLIENT_TESTS.md` + `audit_dependency_client_tests.sh` |
| Single in-package `EventsClient` typealias (`appPhase`; not ADR 0004 composite) | ADR 0002 + [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) + `audit_dependency_client_shapes.sh` (**T-377**) |
| Root inline `live` (4 clients) | [ROOT_DEPENDENCY_CLIENTS.md](./ROOT_DEPENDENCY_CLIENTS.md) + `audit_dependency_layout.sh` |
| Host-wired `liveValue: .unimplemented` (2 clients) | [HOST_WIRED_DEPENDENCY_CLIENTS.md](./HOST_WIRED_DEPENDENCY_CLIENTS.md) + `audit_dependency_layout.sh` |
| Dependency keys: `live` + `test` + `preview` when `noop` exists | 0001, 0002 |
| Keys live under `Swift/Dependencies/` (except `Pond`) | 0003 |
| `reportIssue` for unimplemented; no `IssueReporting` | 0003 |
| Registration composites dedupe by `id` | ADR 0004 + [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) + `audit_composite_registration.sh` (init/register; mesh + tests **T-349–T-354**) |
| Metadata: `UserInfoContainer`, `Theme` layout, `FeatureFlag.provider` | 0005 |
| `Theme.cornerRadius` canonical; `AppConstants.cornerRadius` forwarder only | 0005 + `audit_layout_ssot.sh` |
| Theme spacing: `Theme.init` uses `CGFloat.s5`/`.s3`; frozen `s1`…`s8` | 0005 + `audit_layout_ssot.sh`, `audit_spacing_scale.sh` |
| Parallel CI: Theme spacing reset + `@Suite(.serialized)` on `ThemeLayoutTests` | `TEST_CI_POLICY.md` + `audit_theme_test_isolation.sh` + `audit_ci_test_policy.sh` |
| CI test budgets (runtime skips + serialized suites) | `TEST_CI_POLICY.md` + `audit_ci_test_policy.sh` + `audit_governance_metrics.sh` |
| Layer import allowlists | 0003 + `audit_layer_imports.sh` |
| Headline metrics match inventories | `audit_governance_metrics.sh` |
| **2** colocated-cache `nonisolated(unsafe)` only (**T-662**); `AssociatedObjectKey` tokens | 0006 + `audit_concurrency_inventory.sh`, `audit_associated_object_keys.sh` |
| `@unchecked Sendable` inventory parity | 0007 + `audit_unchecked_sendable_inventory.sh` |
| Product gates ↔ Sendable budget (**T-439**); P-002 / P-003 SSOT parity | ADR 0008 + [PRODUCT_GATES.md](./PRODUCT_GATES.md) + `audit_product_gates.sh` (**T-446**) |
| macOS CI `@unchecked` holds | 0009 + `audit_unchecked_sendable_ci_holds.sh` |
| Platform `+Live` / `+LiveDelegate` split | ADR 0010 + `DEPENDENCY_LIVE_WIRING.md` + `audit_dependency_layout.sh` + `ci_holds` (**T-597**–**T-603**) |
| Sync `+Live` / `+LiveEngine` split (E-007) | `DEPENDENCY_LAYOUT.md` + `audit_dependency_layout.sh` (**T-611**–**T-612**) |
| Pond Codable `get`/`set` SSOT | 0011 + [POND_STORAGE.md](./POND_STORAGE.md) + `audit_registry_catalog.sh` (T-334–T-346) |
| JSON `Encoder()` / `Decoder()` sites | [CODING_DEFAULTS.md](./CODING_DEFAULTS.md) + `audit_coding_defaults.sh` (T-348) |

## Inventories

- [GOVERNANCE_METRICS.md](./GOVERNANCE_METRICS.md) — enforced snapshot of headline budgets (inventories + CI test counts)
- [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md) — parallel implementations, `#warning` budget (0)
- [CONCURRENCY_INVENTORY.md](./CONCURRENCY_INVENTORY.md) — `nonisolated(unsafe)` budget (**2**; **T-662** `Date._cache` SSOT)
- [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) — `@unchecked Sendable` budget (7)
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — macOS CI failed reduction patterns
- [SPACING_SCALE.md](./SPACING_SCALE.md) · [FORMATTING_DEFAULTS.md](./FORMATTING_DEFAULTS.md) · [CODING_DEFAULTS.md](./CODING_DEFAULTS.md)
- [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md) · [EXTENSION_INDEXES.md](./EXTENSION_INDEXES.md) · [FOUNDATION_INDEXES.md](./FOUNDATION_INDEXES.md) · [LAYER_IMPORTS.md](./LAYER_IMPORTS.md)
- [PROGRESS.md](./PROGRESS.md) — completed rounds

## macOS verification

PR branch CI (`.github/workflows/ci.yml`) uses **concurrency: cancel-in-progress** — batch commits before push so macOS jobs are not superseded. **Hosted macOS** runners may **queue or cancel** when capacity is constrained (verify `conclusion: success` via `gh`, not cancel annotations alone).

`make build` · `make test` · `make lint` · `make audit-architecture` (Xcode required). Latest **green** macOS CI: **`15954855`** ([run 46735301629](https://github.com/zmian/xcore/actions/runs/46735301629)) — **T-763** `AddressSearchResult.request()` test + proof-router mesh **T-757**–**T-762**; **P-005** prep **T-733**/**T-737** (budget **7**). Prior **`9c90a8ef`** ([46717150183](https://github.com/zmian/xcore/actions/runs/46717150183)) — **T-748**; **`56e3a891`** ([46690107891](https://github.com/zmian/xcore/actions/runs/46690107891)) — **T-739**–**T-745**; **`d32758c1`** ([46685295434](https://github.com/zmian/xcore/actions/runs/46685295434)) — **T-737** `addressSearchRequest`. **P-004** budget **7** at **`53e963db`**. Next **7→6**: [PRODUCT_GATES.md](./PRODUCT_GATES.md) **P-005** rank **1**.