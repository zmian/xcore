# `@unchecked Sendable` reduction roadmap

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Agent queue for lowering the budget in [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) (ADR 0007; site buckets **T-439**: **1+5+1**).  
**Open annotations: 7** (must match `make audit-architecture`).  
**CI holds:** do not re-attempt patterns in [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) (`audit_unchecked_sendable_ci_holds.sh`, incl. E-009 `Cache`).  
**Product gates:** [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-446**; **P-002**–**P-005**; **P-004** /**T-672**; **P-005** /**T-676**).

## Active code track (post T-395, T-419)

Events/composites doc mesh **T-366–T-391** is closed ([TASK_POOL.md](./TASK_POOL.md)). Session/review Pond enforcement **T-517**–**T-534** is closed ([LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md)). ADR **0012** dependency payloads **T-546–T-563** is closed — [§ below](#adr-0012-dependency-payloads-closed-t-546t-563). Do **not** retry E-001–E-013 patterns without a new API design. Eligible next work:

| Priority | Site | Requirement |
| --- | --- | --- |
| Done | **E-011** `LiveAudioClient` | **T-627** — [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md); budget **16→15** |
| Done | Push host delegate (**P-004**) | **T-717** — package `+LiveDelegate` removed; budget **8→7** rank **1** |
| Dependency | Platform delegate (**1** site) | Address **P-005** — [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) rank **1** (**7→6**) |
| Product | **P-002** / **P-003** | Doc mesh **closed T-587–T-594** (**T-595**); removals still blocked — [PRODUCT_GATES.md](./PRODUCT_GATES.md) |
| Keep | Primitives E-003–E-004 | Conditional `@unchecked` — [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) |
| Done | Component call-site spikes | **T-400–T-415** — [§ below](#component-call-site-spikes-closed-t-400t-415) |
| Done | ADR 0012 dependency payloads | **T-546–T-563** — [§ below](#adr-0012-dependency-payloads-closed-t-546t-563) |
| Done | Dependency delegate doc mesh | **T-578–T-584** — [§ below](#dependency-delegate-doc-mesh-closed-t-578t-584) |
| Done | Product gate doc mesh | **T-587–T-594** — [§ below](#pending-product-gates-doc-mesh-closed-t-587t-588) |
| Done | Platform `+LiveDelegate` file split | **closed T-597–T-606** — [§ below](#platform-livedelegate-file-split-closed-t-597t-603); push site removed **T-717** |
| Done | E-007 `+LiveEngine` file split | **T-611**–**T-618** — [§ below](#e-007-liveengine-file-split-closed-t-611t-618) |
| Done | **E-006** `Publisher.done(_:)` | **T-633** — [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md); budget **15→14** |
| Done | **E-010** `FormatterCodingFormatStyle` | **T-635** — [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md); budget **14→13** |
| Done | **E-005** `RegexValidationPattern` | **T-637** — [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md); budget **13→12** |
| Done | **E-001** `TransitionStorage` (removed) | E-001 **T-639** — [POPUP_COMPONENT.md](./POPUP_COMPONENT.md); budget **12→11** |
| Done | **E-002** `UserDefaultsPond` | E-002 **T-641** — [POND_STORAGE.md](./POND_STORAGE.md); budget **11→10** |
| Done | **E-002b** `PondKey.Storage` | **T-643** — [POND_STORAGE.md](./POND_STORAGE.md); budget **10→9** |

Budget changes require green macOS CI plus [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) and [GOVERNANCE_METRICS.md](./GOVERNANCE_METRICS.md).

## Component spike queue (T-632)

Ordered work for parallel agents lowering component `@unchecked` annotations (**T-439** bucket; **1** component site remains post **T-660**; **E-006** **closed T-633**; **E-010** **closed T-635**; **E-005** **closed T-637**; **E-001** **closed T-639**; **E-002** **closed T-641**; **E-002b** **closed T-643**). Each item needs a **new** API design — not a repeat of [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) (`audit_unchecked_sendable_ci_holds.sh`). Budget drops require green **macOS** CI plus inventory/metrics updates.

| Rank | Row | E-row | Call-site audit | SSOT |
| --- | --- | --- | --- | --- |
| Done | `Publisher+Extensions` / `DoneSubscriptionLifetime` | E-006 **T-633** | `audit_combine_done_call_sites.sh` (**T-408**) | [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md) |
| Done | FormatterCodingFormatStyle (removed) | E-010 **T-635** | `audit_formatter_coding_call_sites.sh` (**T-404**) | [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md) |
| Done | RegexValidationPattern (removed) | E-005 **T-637** | `audit_validation_regex_call_sites.sh` (**T-402**) | [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md) |
| Done | `Popup` / `TransitionStorage` (removed) | E-001 **T-639** | `audit_popup_transition_call_sites.sh` (**T-412**) | [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) |
| Done | `Pond+UserDefaults` / `UserDefaultsPond` | E-002 **T-641** | `audit_pond_userdefaults_call_sites.sh` (**T-415**) | [POND_STORAGE.md](./POND_STORAGE.md) |
| Done | `PondKey` / `Storage` | **T-643** | inventory | [POND_STORAGE.md](./POND_STORAGE.md) |
| Done | `Cache` / `CacheNSCacheDelegate` (removed) | **T-660**; E-009e **T-658** | `audit_cache_call_sites.sh` (**T-400**; **T-654**) | [CACHE_COMPONENT.md](./CACHE_COMPONENT.md); **`Value: Sendable`** **T-655**; class `@unchecked` **T-658** |

**Out of scope here:** dependency delegates (**1** site — [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md); push removed **T-717**); sendable primitives (**5** — [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md)).

## ADR 0012 dependency payloads (closed **T-546–T-563**)

- **Code:** plain `Sendable` `AppPhase` + `PushNotificationResponseSnapshot` (**T-546–T-555**); budget **16** (pre **T-627**).
- **Hygiene:** per-key docs, layout guards, product-gate SSOT, bucket mesh (**T-556–T-573**); macOS green **`8e131a82`** ([run 46424164811](https://github.com/zmian/xcore/actions/runs/46424164811)).
- **ADR:** [adr/0012-sendable-event-payloads.md](./adr/0012-sendable-event-payloads.md). Do not reopen without a new ADR.

## ADR 0012 encode SSOT (closed **T-574–T-575**)

- **T-574:** `AppPhaseRemoteNotificationPayload` uses shared encode/decode (no parallel `JSONSerialization` path).
- **T-575:** ``AppPhasePayloadSnapshotEncoding`` deep module; launch/open-URL payloads call into it only.
- **Enforce:** `audit_dependency_client_shapes.sh` (encode file SSOT; `JSONSerialization` confined to encoding module); `audit_dependency_layout.sh`.
- macOS green **`cc145e4a`** ([run 46436158565](https://github.com/zmian/xcore/actions/runs/46436158565)).

## Dependency delegate doc mesh (closed **T-578–T-584**)

- **T-578:** per-key CLIENT docs § `@unchecked` site (**T-422**); `audit_dependency_unchecked_sendable_sites.sh`.
- **T-579:** [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md) + [GOVERNANCE_SSOT_MESHES.md](./GOVERNANCE_SSOT_MESHES.md).
- **T-580:** [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md) + [ARCHITECTURE_MAP.md](./ARCHITECTURE_MAP.md) + `AGENTS.md`.
- **T-581:** roadmap + `AGENTS.md` closure declaration.
- **T-582:** [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) Sendable row; **T-583:** [REGISTRY_CATALOG.md](./REGISTRY_CATALOG.md) + [AUDIT_INDEX.md](./AUDIT_INDEX.md); **T-584:** [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) + [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md).
- **Enforce:** `audit_dependency_per_key_live_ssot.sh`, `audit_dependency_unchecked_sendable_sites.sh`, `audit_registry_catalog.sh`, `audit_audit_index.sh`, `audit_unchecked_sendable_inventory.sh`, `DEPENDENCY_LIVE_WIRING.md` (**T-584**). Do not scatter delegate doc rows without updating those audits.

## Platform `+LiveDelegate` file split (closed T-597–T-606)

- **T-597–T-603:** `AddressSearchClient+LiveDelegate.swift` (+ push split, removed **T-717**); cross-file access fix; `audit_dependency_layout.sh` (**T-603**).
- **T-600–T-602:** SSOT mesh (ADR **0010**, **0002**, routers, per-key index, `GOVERNANCE_SUMMARY`).
- **T-603:** `audit_dependency_layout.sh` requires delegate files and forbids `Live…Delegate` types in `+Live.swift`; `AGENTS.md`, `LAYOUT_INDEXES`, `ARCHITECTURE_MAP`, `ENTROPY_INVENTORY`.
- macOS green **`4cab0561`** ([run 46528025887](https://github.com/zmian/xcore/actions/runs/46528025887)) for splits; macOS green **`f1afe414`** (**T-601**–**T-604**); macOS green **`e5bea2dd`** ([run 46536579008](https://github.com/zmian/xcore/actions/runs/46536579008)) for **T-607**–**T-610** pivot; budget **16**.

## E-007 `+LiveEngine` file split (closed **T-611–T-618**)

- **T-611**–**T-612:** `AudioPlayerClient+LiveEngine.swift`, `SessionCounterClient+LiveEngine.swift`; `audit_dependency_layout.sh` generalized.
- **T-613**–**T-617:** SSOT mesh (`DEPENDENCY_LIVE_WIRING`, catalog, registry, ADR **0010** cross-ref, `AGENTS.md`).
- **T-618:** macOS green **`c3bcb5da`** ([run 46544694936](https://github.com/zmian/xcore/actions/runs/46544694936)) mesh; macOS green **`57e7ae81`** ([run 46541650184](https://github.com/zmian/xcore/actions/runs/46541650184)) code splits; budget **16**.
- **Enforce:** `audit_dependency_layout.sh`, `audit_dependency_client_shapes.sh`, `audit_registry_catalog.sh`, `DEPENDENCY_LAYOUT.md`. **E-011** closed **T-627**.

## E-006 `Publisher.done` (closed **T-633** / **T-634**)

- **Code:** file-private `DoneSubscriptionLifetime` per call (not global `@unchecked` holder; not nested in generic `done`).
- **Enforce:** `audit_combine_done_call_sites.sh`, `audit_unchecked_sendable_ci_holds.sh`.
- macOS green **`bb5579c5`** ([run 46555042458](https://github.com/zmian/xcore/actions/runs/46555042458)); budget **15→14**.

## E-010 `FormatterCodingFormatStyle` (closed **T-635**)

- **Code:** removed `CodingFormatStyle+Formatter.swift`; tests use `.string` `@Sendable` closures (no stored `Formatter`).
- **Enforce:** `audit_formatter_coding_call_sites.sh`, `audit_unchecked_sendable_ci_holds.sh`.
- macOS green **`eeb86b22`** ([run 46557974088](https://github.com/zmian/xcore/actions/runs/46557974088)); budget **14→13** (**T-636**).

## E-005 `RegexValidationPattern` (closed **T-637**)

- **Code:** removed `regex(Regex<Output>)` and `RegexValidationPattern`; string `regex(String)` unchanged (**2** call sites).
- **Enforce:** `audit_validation_regex_call_sites.sh`, `audit_unchecked_sendable_ci_holds.sh`.
- macOS green **`69a6bf72`** ([run 46559423941](https://github.com/zmian/xcore/actions/runs/46559423941)); budget **13→12** (**T-638**).

## E-001 `Popup.TransitionStorage` (closed **T-639**)

- **Code:** `Popup.Transition` token; remove `TransitionStorage`; **breaking** `Popup.Style.init` takes `Popup.Transition` ([POPUP_COMPONENT.md](./POPUP_COMPONENT.md)).
- **Enforce:** `audit_popup_transition_call_sites.sh`, `audit_unchecked_sendable_ci_holds.sh`.
- macOS green **`ab22bd76`** ([run 46562412760](https://github.com/zmian/xcore/actions/runs/46562412760)); budget **12→11** (**T-640**). Prior **`375c00f0`** failed: `Alignment` / `Edge.Set` not `Hashable` in `Style.hash(into:)`.

## E-002 `UserDefaultsPond` (closed **T-641**)

- **Code:** `suiteName: String?` backend; plain `Sendable`; **breaking** `init(suiteName:)` / `.userDefaults(suiteName:)` ([POND_STORAGE.md](./POND_STORAGE.md)).
- **Enforce:** `audit_pond_userdefaults_call_sites.sh`, `audit_unchecked_sendable_ci_holds.sh`.
- macOS green **`fd6a24b3`** ([run 46564451156](https://github.com/zmian/xcore/actions/runs/46564451156)); budget **11→10** (**T-642**).

## E-002b `PondKey.Storage` (closed **T-643**)

- **Code:** `KeychainAuthenticationPolicy` token; plain `Sendable` `Storage`; **breaking** `keychain(policy: KeychainAuthenticationPolicy)` + `Storage.keychain(authenticationPolicy:)` ([POND_STORAGE.md](./POND_STORAGE.md)).
- **Enforce:** `audit_unchecked_sendable_ci_holds.sh`.
- macOS green **`a23354bd`** ([run 46566820618](https://github.com/zmian/xcore/actions/runs/46566820618)); budget **10→9** (**T-644**).

## E-011 `LiveAudioClient` (closed **T-627**)

- **Code:** plain `Sendable` `LiveAudioClient` + `@MainActor` `LiveAudioPlayerSession` (not T-254).
- **Enforce:** `audit_unchecked_sendable_ci_holds.sh`, `audit_dependency_unchecked_sendable_sites.sh` (**1** dependency `@unchecked` site; **T-717**).
- macOS green **`e0391d82`** ([run 46550837226](https://github.com/zmian/xcore/actions/runs/46550837226)); budget **16→15**.

## Pending product gates (doc mesh closed **T-587–T-588**)

- **T-587:** [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) / **P-002** budget **16** SSOT (**T-585**).
- **T-588:** [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) / **P-003** defaults scope (**T-550**, **T-558**).
- **T-589:** umbrella closure + index routers (**T-590**) — [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md).
- macOS green **`22860fdc`** ([run 46519577933](https://github.com/zmian/xcore/actions/runs/46519577933)) — doc mesh **closed T-587–T-594**.
- **Removal / default changes** remain product-blocked — [PRODUCT_GATES.md](./PRODUCT_GATES.md).

## P-002 budget SSOT (closed **T-585–T-586**)

- **T-585:** [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) cites package budget SSOT (**T-439** buckets), not stale **18**; [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md) + [AUDIT_INDEX.md](./AUDIT_INDEX.md) mesh **T-578–T-584**; `audit_product_gates.sh` guards.
- **T-586:** `audit_registry_catalog.sh` — `GOVERNANCE_SUMMARY` must cite mesh **T-578–T-584** + **T-585**.
- macOS green **`aa26c614`** ([run 46505152135](https://github.com/zmian/xcore/actions/runs/46505152135); T-587 product-gate mesh).
- **Enforce:** `audit_product_gates.sh`, `audit_registry_catalog.sh`, `audit_date_legacy_format.sh`. **P-002** removal still product-blocked.

## P-003 product-gate mesh (closed **T-558–T-588**)

- **T-558:** plain `AppPhase` `Sendable` + `APP_PHASE_CLIENT` product SSOT (**T-550**); `audit_dependency_keys.sh` / `audit_product_gates.sh`.
- **T-588:** [PRODUCT_GATES.md](./PRODUCT_GATES.md), [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md), [REGISTRY_CATALOG.md](./REGISTRY_CATALOG.md), [GOVERNANCE_SSOT_MESHES.md](./GOVERNANCE_SSOT_MESHES.md) — defaults-only scope (not budget).
- macOS green **`6d28ea10`** ([run 46510876669](https://github.com/zmian/xcore/actions/runs/46510876669)).
- **Enforce:** `audit_product_gates.sh`, `audit_registry_catalog.sh`, `audit_dependency_keys.sh`. **P-003** default change still product-blocked.

## T-439 bucket doc mesh (closed **T-566–T-572**)

- **Scope:** **T-439** bucket parity on routers, metrics, arch map, mesh hub, `AGENTS.md`, layer SSOT, component spikes, `AUDIT_INDEX`, `DEPENDENCY_LIVE_WIRING`, and CI evidence (updated **T-627**).
- **Enforce:** `audit_registry_catalog.sh` spike loop; site inventory and `ci_holds` scripts. Do not scatter bucket copy without updating those audits.

## Component call-site spikes (closed **T-400–T-415**)

Enforced inventories: [CACHE_COMPONENT.md](./CACHE_COMPONENT.md), [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md), [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md), [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md), [POPUP_COMPONENT.md](./POPUP_COMPONENT.md), [POND_STORAGE.md](./POND_STORAGE.md) — see [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md). Tasks **T-400**, **T-402**, **T-404**, **T-408**, **T-412**, **T-415**. Dependency sites: [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) (**T-422**). Primitives: [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) (**T-425**). **44** Linux audits; macOS proof per [TASK_POOL.md](./TASK_POOL.md).

## Primitives (keep conditional `@unchecked`)

Doc: [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) (T-303).

| File | Site |
| --- | --- |
| `ReferenceBox.swift` | `ReferenceBox` / `MutableReferenceBox` extensions |
| `Weak.swift` | `Weak` extension |
| `ValuePublisher.swift` | `ValuePublisher` (E-004) |
| `ExtensibleByAssociatedObject.swift` | `AssociatedObjectKey` (E-003) |

## Dependency / live clients

Index: [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md).

| File | Site | Next lever |
| --- | --- | --- |
| `AddressSearchClient+LiveDelegate.swift` | `LiveAddressSearchCompleterDelegate` | Rank **1** — [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md) (**T-686**); code prep **T-733**/**T-737** (not wired); [adr/0014](./adr/0014-address-search-without-completer.md) **P-005** (**T-676**); **E-014** |
| *(removed T-717)* | `LivePushNotificationsCenterDelegate` | **P-004** closed — host `PushNotificationCenterRouting`; [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) |

## Components

Spike order: [§ Component spike queue (T-632)](#component-spike-queue-t-632).

| File | Site | Next lever |
| --- | --- | --- |
| `Cache.swift` | `Cache` class only (**T-660**) | `NSCache` not `Sendable` (E-009e); plain `Sendable` failed **T-658** |

## Resolved in this PR

- `PondKey.Storage` (T-643, E-002b) — `KeychainAuthenticationPolicy` token; budget **10→9** — [POND_STORAGE.md](./POND_STORAGE.md)
- `UserDefaultsPond` (T-641, E-002) — `suiteName` backend; budget **11→10** — [POND_STORAGE.md](./POND_STORAGE.md)
- `Popup.TransitionStorage` (T-639, E-001) — `Popup.Transition` token; budget **12→11** — [POPUP_COMPONENT.md](./POPUP_COMPONENT.md)
- `FormatterCodingFormatStyle` (T-635, E-010) — removed; tests use `.string` closures — [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md); budget **14→13**
- `Publisher.done(_:)` (T-633, E-006) — `DoneSubscriptionLifetime`; budget **15→14**
- `AppPhase` / `AppPhaseClient` (T-550, ADR 0012) — plain `Sendable`; not a dependency `@unchecked` site
- `AddressSearchResult.swift` (T-113) — struct `Sendable`
- `SessionAwareCache.swift` (T-251) — `Sendable` struct
- `AddressSearchClient+Live.swift` (T-256) — `LiveAddressSearchClient` plain `Sendable`
- `PushNotificationsClient+Live.swift` (T-276) — `LivePushNotificationsClient` plain `Sendable`; delegate split (budget unchanged)

## Budget holds (enforced, not E-rows)

| Site | Guard | Lever |
| --- | --- | --- |
| `AppPhase` | — | Resolved **T-550** |
| `NotificationReceivedHandler` | — | Resolved **T-555** (`PushNotificationResponseSnapshot`) |

Update this file whenever the live count changes.