# Entropy inventory

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Living catalog of parallel implementations, drift, and tracked compiler warnings.  
Pair with `TASK_POOL.md` for execution status.

## Compiler warnings in sources

**Total: 0** `#warning` directives (`make audit-architecture`).

Resolved (Round 47 / T-019):

| Former file | Resolution |
| --- | --- |
| `PushNotificationsClient+Live.swift` | Open notification settings via `@Dependency(\.openURL)` + `URL.notificationSettings` (removed Popup path that segfaulted). |
| `Pond.swift` | Tracked under “Tracked product debt” (Shared migration); no compiler `#warning`. |
| `AddressSearchClient+Live.swift` | Region copy uses existing `Localized` helpers; stringsdict polish remains optional (P-001 scope). |

Resolved (Round 10): removed stale `ProminentButtonStyle` `#warning` (iOS 26 target).

Resolved (Round 13): removed stale Device macOS `#warning`s; `osName` / `family` already return macOS values.

Resolved (Round 222 / **T-246**): removed public `inout`-key associated-object overloads on `ExtensibleByAssociatedObject`; `AssociatedObjectKey` only (ADR 0006; `audit_associated_object_keys.sh`).

Resolved (Round 283 / **T-333**): removed duplicate DEBUG `fatalError` save path from `InMemoryPond` (canonical Pond error SSOT in [FATAL_ERROR_HELPERS.md](./FATAL_ERROR_HELPERS.md)).

Resolved (Round 428 / **T-498**): `HapticFeedback+Live` `makeImpactFeedbackGenerator(style:)` ignored `style` and always used `.light` (non-light impact variants were incorrect).

## Multiple implementations (same semantics)

| Semantics | Locations | Canonical | Action |
| --- | --- | --- | --- |
| Unique-by-id registration | `CompositeFeatureFlagProvider`, `CompositeImageFetcher`, `Analytics` | [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) · [COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md) (**T-349–T-354**) | `audit_composite_registration.sh` — init `uniqued(\.id)` on all three |
| Event client | `EventsClient<Event>`, `AppPhaseClient` typealias | `EventsClient` | [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) (ADR 0002); not ADR 0004 composite (**T-349–T-354**) |
| Address search client | Struct + live engine; nested `Client/` folder | Struct `AddressSearchClient` | **T-107** / **P-001** resolved (`ADDRESS_SEARCH_CLIENT.md`; layout T-187) |
| Date formatting | Modern `FormatStyle` vs `Date.LegacyFormatStyle` | Modern APIs | **P-002** legacy removal (**P-002 Sendable coupling** closed **T-658**); **`FormatterCache`** SSOT **`Date._cache`** (**T-662**); budget **7** (**T-585** / **T-660**) |
| App phase dependency defaults | `testValue` / `previewValue` `.live` vs `.unimplemented` | Documented exception | P-003 (`APP_PHASE_CLIENT.md`); `AppPhase` plain `Sendable` (**T-550**); doc mesh **T-588** |
| ADR 0012 snapshot JSON encode | Was parallel `JSONSerialization` in `AppPhaseRemoteNotificationPayload` | `AppPhasePayloadSnapshotEncoding.swift` | **T-574**–**T-575** closed; `audit_dependency_client_shapes.sh` (**T-576**) |
| Storage | `Pond` vs future Shared | [POND_STORAGE.md](./POND_STORAGE.md) | See tracked debt below |
| Pond `set` encoding branches | Was triplicated in InMemory / UserDefaults / Keychain | `PondCodableStorage.writePayload` | T-334 |
| Pond `set` `PondCodableWrite` switch | Was triplicated switch in variant `set` | `PondCodableStorage.applyWrite` | T-341 (`audit_registry_catalog.sh`) |
| Pond save DEBUG trap `do/catch` | Duplicated in UserDefaults + Keychain | `Pond.applyWriteTrappingSaveErrors` | T-343 |
| Pond variant JSON Codable | Must not appear in `Variants/*.swift` | `Pond+CodableStorage.swift` only | T-346 (`audit_registry_catalog.sh`) |
| Ad-hoc `JSONEncoder()` / `JSONDecoder()` | Was implicit scatter risk | Allowlist in [CODING_DEFAULTS.md](./CODING_DEFAULTS.md) | T-348 (`audit_coding_defaults.sh`) |
| Pond `get` decode branches | Was triplicated in InMemory / UserDefaults / Keychain | `PondCodableStorage.readValue` | T-335 |
| Pond `Data` direct `get` guard | Was triplicated in variants; now inside `readValue` | `PondCodableStorage.storesDataDirectly` (not in variants) | T-338 / T-342 |
| Session count in Pond | `SessionCounterPondStorage` (`sessionCount` key) — track **closed T-517**–**T-534** | [SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md) | `audit_module_placement.sh` (**T-521**); `audit_dependency_per_key_live_ssot.sh` (**T-520**); `audit_dependency_client_shapes.sh` (**T-522** / **T-523** serialized); `audit_dependency_supplemental_tests.sh` (**T-532**) |
| In-memory cache | `Cache` + `ReferenceBox` over `NSCache`; colocated **`FormatterCache`** / **`ImageMemoryCache`** **T-652** / **T-654** | [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) | `audit_cache_call_sites.sh` (**0** production `Cache<…>`; E-009 **T-400**), `audit_unchecked_sendable_ci_holds.sh`, inventory budget |
| Regex in validation rules | `RegexValidationPattern` holder | [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md) | `audit_validation_regex_call_sites.sh` (E-005 **T-402**), `audit_unchecked_sendable_ci_holds.sh` |
| One-shot Combine subscriptions | `DoneSubscriberCancellables` | [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md) | `audit_combine_done_call_sites.sh` (E-006 **T-408**), `audit_unchecked_sendable_ci_holds.sh` |
| Popup style transitions | `Popup.Transition` (resolved) | [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) | `audit_popup_transition_call_sites.sh` (**T-639**); forbid `TransitionStorage` |
| Formatter coding bridge (removed **T-635**) | — | [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md) | `audit_formatter_coding_call_sites.sh` (E-010 closed), `audit_unchecked_sendable_ci_holds.sh` |
| Pond `UserDefaults` variant | `UserDefaultsPond` | [POND_STORAGE.md](./POND_STORAGE.md) § concurrency | `audit_pond_userdefaults_call_sites.sh` (E-002 **T-415**), `ci_holds` |
| Sendable wrapper primitives | `ReferenceBox`, `Weak`, `ValuePublisher`, `AssociatedObjectKey` | [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) | `audit_sendable_primitives_sites.sh` (**T-425**); E-003–E-004 in `ci_holds` |
| `@unchecked Sendable` site budget | **7** = **1+5+1** (**1** dependency + **5** primitive + **1** component); **T-717** P-004; bucket doc mesh **T-566–T-572**; **T-627** E-011; **T-633** E-006; **T-635** E-010; **T-637** E-005; **T-639** E-001; **T-641** E-002; **T-643** E-002b; **T-658** E-009e; **T-660** | [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) § Enforced site inventories (**T-439**) | `audit_unchecked_sendable_inventory.sh`, spikes **T-400–T-415**, `audit_registry_catalog.sh` |
| Sendable reductions vs product gates | **P-002** (`.legacy`) · **P-003** (`AppPhase` defaults) · **P-004** (push delegate, **T-672**) · **P-005** (address completer, **T-676**; code prep **T-733**/**T-737**) | [PRODUCT_GATES.md](./PRODUCT_GATES.md) → [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md) (**T-446**; **P-002** **T-585**; **P-003** **T-588**; gate mesh **T-589**; ADR **0013** / **0014**; [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md); Pond **T-534**; ADR **0012** **T-546–T-563**) | `audit_product_gates.sh`, `audit_registry_catalog.sh` |
| Push notification variant files | `+Noop` / `+Unimplemented` split (only `PushNotificationsClient`) | [VARIANT_SPLIT_CLIENTS.md](./VARIANT_SPLIT_CLIENTS.md) | `audit_dependency_layout.sh` (T-185) |
| Subfolder `+Live` wiring (6 keys) | Sync holder vs async capture vs stateless; E-007 engines in `+LiveEngine.swift` (**T-611**–**T-612**); platform delegates in `+LiveDelegate.swift` | [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) — delegate doc mesh **closed T-578–T-584**; `+LiveDelegate` arc **closed T-597–T-606** | `audit_dependency_layout.sh`, `audit_dependency_client_shapes.sh`, `audit_dependency_unchecked_sendable_sites.sh`, `audit_dependency_per_key_live_ssot.sh`, `audit_unchecked_sendable_ci_holds.sh` (T-282, T-304, **T-422**) |
| Dependency Sendable code queue (**T-607**) | delegate (**1** site; **T-717** push); E-011 **closed T-627** | [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) | `audit_unchecked_sendable_ci_holds.sh`, `audit_dependency_unchecked_sendable_sites.sh` |
| Per-key live + handler doc router | Six subfolder keys; visit/review gate on Pond storage not `+Live` | [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md) · [REQUEST_REVIEW_CLIENT.md](./REQUEST_REVIEW_CLIENT.md) | `audit_dependency_per_key_live_ssot.sh` (**T-513**, **T-520**); supplemental Pond tests (**T-517**, **T-521**, **T-523** serialized) |
| Date relative formatting on CI | `formatted_relative_until_era` / `until_month` | `@Test(.disabled(if: TestEnvironment.isCI))` | `TEST_CI_POLICY.md`, `audit_ci_test_policy.sh` (T-190–T-191) |

## Tracked product debt (no `#warning`)

| Item | Notes |
| --- | --- |
| Pond → Point-Free Shared | Large migration; [POND_STORAGE.md](./POND_STORAGE.md) is SSOT until deliberate replacement. |
| AddressSearch stringsdict | Finer plural localization for region errors; current `Localized` paths are shippable. |

## Dependency client shapes

| Shape | Count | Examples |
| --- | --- | --- |
| Struct + closures | Majority | `OpenURLClient`, `QRCodeClient` |
| Protocol + conformers | 0 | — (resolved P-001 / T-107) |
| Typealias over `EventsClient` | 1 | `AppPhaseClient` |
| Host-wired (`liveValue: .unimplemented` in package) | 2 | `AppMonitoring`, `AppStatus` ([HOST_WIRED_DEPENDENCY_CLIENTS.md](./HOST_WIRED_DEPENDENCY_CLIENTS.md), T-177) |

## Enforcement coverage

| Concern | Tool |
| --- | --- |
| New source file placement | [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md) + `audit_*_index.sh` |
| Component domain deep docs | [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md) + `audit_swiftui_component_index.sh` (21/21 SwiftUI) |
| Extension routing (all layers) | [EXTENSION_SSOT_MESHES.md](./EXTENSION_SSOT_MESHES.md) + `audit_{extensions,swiftui_extensions,cocoa_extensions}_index.sh` |
| Dependency keys | `audit_dependency_keys.sh` |
| Dependency folder layout (+Live / root / host-wired) | `audit_dependency_layout.sh` (`DEPENDENCY_LAYOUT.md`) |
| Dependency client shapes | `audit_dependency_client_shapes.sh` — one `EventsClient` typealias (ADR 0002; not ADR 0004, **T-389**); P-001; host-wired T-178; live guards T-276–T-281 |
| Live client SSOT mesh | `GOVERNANCE_SUMMARY.md` + `audit_registry_catalog.sh` (T-282) |
| Dependency client tests | `audit_dependency_client_tests.sh` (`DEPENDENCY_CLIENT_TESTS.md`, T-198+) |
| Supplemental dependency tests | `audit_dependency_supplemental_tests.sh` (`DEPENDENCY_SUPPLEMENTAL_TESTS.md`, T-216; `SessionCounterPondStorageTests` + serialized suite **T-532**) |
| Dependency `@unchecked` sites | `audit_dependency_unchecked_sendable_sites.sh` (`DEPENDENCY_UNCHECKED_SENDABLE.md` § Site inventory, **T-422**) |
| Sendable primitive `@unchecked` sites | `audit_sendable_primitives_sites.sh` (`SENDABLE_PRIMITIVES.md` § Site inventory, **T-425**) |
| Module placement / unimplemented copy | `audit_module_placement.sh` |
| Layer import allowlists | `audit_layer_imports.sh` |
| `nonisolated(unsafe)` count | `audit_concurrency_inventory.sh` |
| `@unchecked Sendable` count | `audit_unchecked_sendable_inventory.sh` (ADR 0007) |
| Product gates ↔ Sendable budget | `audit_product_gates.sh` (**T-446**; mesh **T-587–T-589**) |
| `@unchecked` CI-proven holds | `audit_unchecked_sendable_ci_holds.sh` (ADR 0009, `UNCHECKED_SENDABLE_CI_EVIDENCE.md`) |
| macOS CI proof recording | [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md) · [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — `gh` **success** only (**T-752**); latest green **`9c90a8ef`** (**T-748**) | `audit_registry_catalog.sh`, `audit_unchecked_sendable_ci_holds.sh` |
| Associated-object keys | `audit_associated_object_keys.sh` (ADR 0006) |
| `#warning` count | `audit_compiler_warnings.sh` |
| Layout / spacing | `audit_layout_ssot.sh`, `audit_spacing_scale.sh` |
| Parallel Theme test spacing | `audit_theme_test_isolation.sh`, `audit_ci_test_policy.sh` (`TEST_CI_POLICY.md`) |
| Serialized Swift Testing suites | `audit_ci_test_policy.sh` (`TEST_CI_POLICY.md` § Serialized test suites) |
| CI test budgets (compile / runtime / serialized) | `GOVERNANCE_METRICS.md` + `audit_governance_metrics.sh` + `audit_ci_test_policy.sh` |
| Formatting defaults | `audit_formatting_defaults.sh` |
| Legacy date format | `audit_date_legacy_format.sh` (P-002) |
| Coding numeric defaults | `audit_coding_defaults.sh` |
| Composite dedupe | `audit_composite_registration.sh` (ADR 0004 provider lists; not `EventsClient`, **T-389**) |
| Product gates | `audit_product_gates.sh` (ADR 0008) |