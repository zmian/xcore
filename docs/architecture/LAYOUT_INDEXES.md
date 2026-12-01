# Source layout routing (where new code goes)

Use this router before adding files under `Sources/Xcore/`. Layer map: [ARCHITECTURE_MAP.md](./ARCHITECTURE_MAP.md). Module boundaries: [adr/0003-module-boundaries.md](./adr/0003-module-boundaries.md).

| You are adding… | Hub | Audit(s) |
| --- | --- | --- |
| Domain logic (feature area) | [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md) → [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md) | `audit_*_component_index.sh` |
| Single-file type/view in `*/Components/*.swift` | [COMPONENT_ROOT_PRIMITIVES_INDEX.md](./COMPONENT_ROOT_PRIMITIVES_INDEX.md) → layer SSOT | `audit_*_component_index.sh` (root section) |
| Extension on stdlib / Apple types | [EXTENSION_INDEXES.md](./EXTENSION_INDEXES.md) → layer index | `audit_*_extensions_index.sh` |
| Cross-cutting helper, protocol, or `@propertyWrapper` | [FOUNDATION_INDEXES.md](./FOUNDATION_INDEXES.md) → [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) | `audit_helpers_index.sh`, `audit_sendable_primitives_sites.sh` (**T-425**), etc. |
| `@Dependency` client | [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) + [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md) · [adr/0002](./adr/0002-dependency-client-template.md) | `audit_dependency_layout.sh`, `audit_dependency_unchecked_sendable_sites.sh` (**T-422**) |
| Event pub/sub (`EventsClient<Event>`) | [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) (ADR 0002; not ADR 0004 composite) | `audit_dependency_client_shapes.sh` |
| Id-dedupe provider/fetcher list | [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) · [COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md) (**T-349–T-354**; Analytics init dedupe) | `audit_composite_registration.sh` |
| Cross-layer `import` (exception) | [LAYER_IMPORTS.md](./LAYER_IMPORTS.md) | `audit_layer_imports.sh` |
| Cocoa blocks / associated-object protocol | [COCOA_SUPPORTING_INDEX.md](./COCOA_SUPPORTING_INDEX.md) | `audit_cocoa_supporting_index.sh` |
| Product sign-off before removal / behavior change | [PRODUCT_GATES.md](./PRODUCT_GATES.md) | `audit_product_gates.sh` |
| Theme spacing / layout globals | [SPACING_SCALE.md](./SPACING_SCALE.md) | `audit_spacing_scale.sh`, `audit_layout_ssot.sh` |
| `pond` dependency (ADR 0003 exception) | [POND_STORAGE.md](./POND_STORAGE.md) | `audit_module_placement.sh`, `audit_registry_catalog.sh` (variant contract T-345) |
| Legacy date formatting (**P-002**, do not extend) | [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) | `audit_date_legacy_format.sh` |
| App phase test defaults (**P-003**) | [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) | `audit_product_gates.sh` |
| Shared formatting / random bounds | [FORMATTING_DEFAULTS.md](./FORMATTING_DEFAULTS.md) | `audit_formatting_defaults.sh` |
| JSON `encodeAsString` default | [CODING_DEFAULTS.md](./CODING_DEFAULTS.md) | `audit_coding_defaults.sh` |
| CI test policy (skips, serialization) | [TEST_CI_POLICY.md](./TEST_CI_POLICY.md) | `audit_ci_test_policy.sh` |
| macOS proof after behavioral push | [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md) · [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) | verify `gh` **success** (**T-752**); latest green **`9c90a8ef`** (**T-748**) |

**Dependencies** otherwise live only under `Swift/Dependencies/` (see ADR 0003).  
Gate index: [PRODUCT_GATES.md](./PRODUCT_GATES.md).

### Dependency layout sub-SSOT

See [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) § Layout sub-SSOT. **Subfolder `+Live` router:** [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md) (**T-513**; `@unchecked` delegate rows **T-422** / **T-578**). Pattern docs (all link back here):

[ROOT_DEPENDENCY_CLIENTS.md](./ROOT_DEPENDENCY_CLIENTS.md) · [HOST_WIRED_DEPENDENCY_CLIENTS.md](./HOST_WIRED_DEPENDENCY_CLIENTS.md) · [VARIANT_SPLIT_CLIENTS.md](./VARIANT_SPLIT_CLIENTS.md) · [LEGACY_DEPENDENCY_FOLDER_SUFFIX.md](./LEGACY_DEPENDENCY_FOLDER_SUFFIX.md) · [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) · [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md) (**P-005** **T-733**/**T-737**) · [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) · [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md) · [HAPTIC_FEEDBACK_CLIENT.md](./HAPTIC_FEEDBACK_CLIENT.md) · [REQUEST_REVIEW_CLIENT.md](./REQUEST_REVIEW_CLIENT.md) · [SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md) · [SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md) · [DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md) · [DEPENDENCY_SUPPLEMENTAL_TESTS.md](./DEPENDENCY_SUPPLEMENTAL_TESTS.md) · [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) · [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) · [STATELESS_LIVE_DEPENDENCY_CLIENTS.md](./STATELESS_LIVE_DEPENDENCY_CLIENTS.md)

### Inventories and budgets (concurrency / warnings)

Before adding `nonisolated(unsafe)`, `#warning`, or `@unchecked Sendable`, update the matching inventory and [GOVERNANCE_METRICS.md](./GOVERNANCE_METRICS.md).

| Concern | Doc | Audit |
| --- | --- | --- |
| Headline snapshot | [GOVERNANCE_METRICS.md](./GOVERNANCE_METRICS.md) | `audit_governance_metrics.sh` |
| Parallel implementations / `#warning` | [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md) | `audit_compiler_warnings.sh` |
| `nonisolated(unsafe)` (budget **3**; colocated cache **T-658**) | [CONCURRENCY_INVENTORY.md](./CONCURRENCY_INVENTORY.md) | `audit_concurrency_inventory.sh` |
| `@unchecked Sendable` (budget **7**; **T-439** **1+5+1**) | [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) | `audit_unchecked_sendable_inventory.sh` |
| Sendable reduction queue | [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md) | (paired with inventory audit) |
| macOS CI failed reductions | [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) | `audit_unchecked_sendable_ci_holds.sh` |
| Dependency Sendable map (14 keys) | [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) → per-key § `@unchecked` site via [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md) (**T-578**) | `audit_dependency_unchecked_sendable_sites.sh` (**T-422**) + `ci_holds` |
| `@unchecked` doc mesh (**7** sites) | [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md) (**T-579**; **T-717**) | `audit_unchecked_sendable_inventory.sh` (T-307) |

## Agent work queue (post mesh)

The placement router mesh (**T-224–T-244**, root primitives **T-331–T-332**) is complete: hubs, domain + root primitive indexes, extension meshes ([EXTENSION_SSOT_MESHES.md](./EXTENSION_SSOT_MESHES.md)), inventories, and ADR 0002/0003 links are enforced by `audit_registry_catalog.sh` and related audits.

Session/review Pond track is **closed** (**T-517**–**T-534**; mesh [GOVERNANCE_SSOT_MESHES.md](./GOVERNANCE_SSOT_MESHES.md)). No further Pond doc mesh without a new ADR.

Component `@unchecked` call-site audits are closed (**T-400–T-415**; **44** Linux checks). Dependency delegate doc mesh **closed** (**T-578**–**T-584**): hub inventory ↔ per-key CLIENT § **T-422**. Platform `+LiveDelegate` file split **closed T-597–T-606** (ADR **0010**; `audit_dependency_layout.sh`; macOS **`e5bea2dd`**). Sync **E-007** `+LiveEngine` **closed T-611**–**T-619** (`audioPlayer`, `sessionCounter`; macOS **`57e7ae81`** / **`c3bcb5da`**; roadmap §). **E-011** **closed T-627** (macOS **`e0391d82`**, **T-628**). Dependency track (**T-419**) — delegates only. Independent **code** work follows [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md) — **Component spike queue (T-632)**; call-site audits **T-400–T-415** closed; product **P-002** / **P-003**. Budget **7** (**T-439** **1+5+1**; **T-717** P-004); green **macOS** CI for reductions. ADR **0012** payload + encode tracks **closed** (**T-546–T-563**, **T-574–T-576**). Do not repeat [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) patterns.

Product sign-off still gates **P-002** / **P-003** ([PRODUCT_GATES.md](./PRODUCT_GATES.md)); pending gate doc meshes **closed T-587–T-588** (**T-589**; index routers **T-590**; layer SSOT **T-592**; topic **T-594**; **T-595** proof **`22860fdc`**). Removal/default change still blocked. **T-446** product/Sendable **documentation mesh is closed** (**T-492**); next levers are **code** (roadmap) or product input, not new gate-routing docs.