# Architecture audit index

Run from repo root: **`make audit-architecture`** (no Xcode). Wired in `.github/workflows/ci.yml`.  
Agent start: [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md) · [REGISTRY_CATALOG.md](./REGISTRY_CATALOG.md) · placement [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md).

**macOS CI:** requires Homebrew `ripgrep`; scripts target **Bash 3.2** (no `mapfile`, no associative arrays). Linux agents may use newer Bash — keep scripts portable. Record latest-green only when `gh` shows check-run **`conclusion: success`** (**T-752**); head proof **`9c90a8ef`** (**T-748**) — [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md) · [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md).

**Sendable site buckets (**T-439**):** **1+5+1** — `audit_dependency_unchecked_sendable_sites.sh` (**1**; push removed **T-717**; per-key § **T-578** via `audit_dependency_per_key_live_ssot.sh`), `audit_sendable_primitives_sites.sh` (**5**), component call-site audits **T-400–T-415** (**1**); delegate doc mesh **closed T-578–T-584**; total parity via `audit_unchecked_sendable_inventory.sh`.

| Script | Enforces |
| --- | --- |
| `BuildTools/Scripts/audit_cocoa_component_index.sh` | `COCOA_COMPONENT_INDEX.md` matches `Cocoa/Components/` domain folders. |
| `BuildTools/Scripts/audit_cocoa_extensions_index.sh` | `COCOA_EXTENSIONS_INDEX.md` matches `Cocoa/Extensions/` layout. |
| `BuildTools/Scripts/audit_cocoa_supporting_index.sh` | `COCOA_SUPPORTING_INDEX.md` matches `Cocoa/Blocks/` and `Cocoa/Protocols/`. |
| `BuildTools/Scripts/audit_helpers_index.sh` | `HELPERS_INDEX.md` matches `Swift/Helpers/*.swift` count. |
| `BuildTools/Scripts/audit_swift_protocols_index.sh` | `SWIFT_PROTOCOLS_INDEX.md` matches `Swift/Protocols/` file count. |
| `BuildTools/Scripts/audit_swift_property_wrappers_index.sh` | `SWIFT_PROPERTY_WRAPPERS_INDEX.md` matches `Swift/PropertyWrappers/` file count. |
| `BuildTools/Scripts/audit_ci_test_policy.sh` | `TEST_CI_POLICY.md` matches CI test guards (compile exclusion, runtime skips, serialized suites, Theme reset). |
| `BuildTools/Scripts/audit_theme_test_isolation.sh` | `resetThemeSpacingSSOTForParallelTesting()` (`.s5`/`.s3`) + call sites (`TEST_CI_POLICY.md`). |
| `BuildTools/Scripts/audit_extensions_index.sh` | `EXTENSIONS_INDEX.md` matches `Swift/Extensions/` folders and root file count. |
| `BuildTools/Scripts/audit_component_index.sh` | `COMPONENT_INDEX.md` total matches `Swift/Components/` domain folders. |
| `BuildTools/Scripts/audit_swiftui_component_index.sh` | `SWIFTUI_COMPONENT_INDEX.md` matches `SwiftUI/Components/` folders. |
| `BuildTools/Scripts/audit_swiftui_extensions_index.sh` | `SWIFTUI_EXTENSIONS_INDEX.md` matches `SwiftUI/Extensions/` layout. |
| `BuildTools/Scripts/audit_dependency_registry.sh` | `DEPENDENCY_REGISTRY.md` total, key paths, live wiring table + host-wired rows (T-179). |
| `BuildTools/Scripts/audit_dependency_layout.sh` | `DEPENDENCY_LAYOUT.md` totals; subfolder `+Live` / `+LiveDelegate` paths (**T-597**–**T-603**); `ROOT_INLINE_LIVE`; `HOST_WIRED`; `VARIANT_SPLIT_CLIENTS`; `DEPENDENCY_LIVE_WIRING` link (T-174–T-185, T-269). |
| `BuildTools/Scripts/audit_dependency_keys.sh` | Every `DependencyKey` has `testValue`; `previewValue` when `noop`/`empty` exists (see ADR 0001–0002). |
| `BuildTools/Scripts/audit_dependency_client_shapes.sh` | `ENTROPY_INVENTORY` client shapes: zero protocol clients; struct `AddressSearchClient`; one `EventsClient` typealias (ADR 0002; not ADR 0004 — [EVENTS_CLIENT.md](./EVENTS_CLIENT.md), **T-387**); **2** host-wired clients (`AppMonitoring`, `AppStatus`). |
| `BuildTools/Scripts/audit_dependency_per_key_live_ssot.sh` | [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md) — six subfolder `+Live` per-key docs (**T-513**); **T-422** on delegate keys (**T-578**). |
| `BuildTools/Scripts/audit_dependency_client_tests.sh` | `DEPENDENCY_CLIENT_TESTS.md` — 14 keys, on-disk paths; `appPhase` event hub SSOT (ADR 0002 vs 0004, **T-387**). |
| `BuildTools/Scripts/audit_dependency_supplemental_tests.sh` | `DEPENDENCY_SUPPLEMENTAL_TESTS.md` — non-registry dependency test paths. |
| `BuildTools/Scripts/audit_dependency_unchecked_sendable_sites.sh` | `DEPENDENCY_UNCHECKED_SENDABLE.md` — **1** `@unchecked` site (**T-717**); per-key CLIENT § mesh (**T-422**, **T-578**). |
| `BuildTools/Scripts/audit_sendable_primitives_sites.sh` | `SENDABLE_PRIMITIVES.md` — **5** conditional `@unchecked` sites in **4** primitive files (**T-425**). |
| `BuildTools/Scripts/audit_concurrency_inventory.sh` | `nonisolated(unsafe)` count matches `CONCURRENCY_INVENTORY.md`. |
| `BuildTools/Scripts/audit_unchecked_sendable_inventory.sh` | `@unchecked Sendable` count matches `UNCHECKED_SENDABLE_INVENTORY.md` (ADR 0007). |
| `BuildTools/Scripts/audit_unchecked_sendable_ci_holds.sh` | CI holds E-001–E-014; macOS proof rows (**T-722**, **T-730**–**T-748**); `fromCompletionDisplayStrings` hold (**T-731**); verify `gh` **success** (**T-752**); platform delegates (ADR 0010); ADR **0012** payload SSOT (**T-550**, **T-555**). Hub: [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md). |
| `BuildTools/Scripts/audit_associated_object_keys.sh` | No `nonisolated(unsafe)`; `AssociatedKey` uses `UInt8` tokens (ADR 0006). |
| `BuildTools/Scripts/audit_module_placement.sh` | `DependencyKey` under `Swift/Dependencies/` (Pond excepted); no `IssueReporting`; canonical `Unimplemented:` strings (ADR 0003). |
| `BuildTools/Scripts/audit_layer_imports.sh` | Cross-layer imports match `LAYER_IMPORTS.md` (Cocoa→SwiftUI, Swift/Components→UIKit; ADR 0003). |
| `BuildTools/Scripts/audit_compiler_warnings.sh` | `#warning` count matches `ENTROPY_INVENTORY.md`. |
| `BuildTools/Scripts/audit_layout_ssot.sh` | Layout on `Theme`; `AppConstants.cornerRadius` forwarder only; `Theme.init` spacing uses `.s5`/`.s3` (ADR 0005). |
| `BuildTools/Scripts/audit_spacing_scale.sh` | Frozen `CGFloat.s1`…`s8`; `s3`/`s5` parity with theme-owned defaults in `SPACING_SCALE.md`. |
| `BuildTools/Scripts/audit_formatting_defaults.sh` | Frozen masking/fraction/random defaults match `FORMATTING_DEFAULTS.md`. |
| `BuildTools/Scripts/audit_date_legacy_format.sh` | `DATE_LEGACY_FORMAT.md` — single `.legacy` call site until P-002. |
| `BuildTools/Scripts/audit_cache_call_sites.sh` | `CACHE_COMPONENT.md` — budgeted `Cache<…>` production sites (E-009 spike **T-400**). |
| `BuildTools/Scripts/audit_validation_regex_call_sites.sh` | `VALIDATION_COMPONENT.md` — `regex` overload call sites (E-005 spike **T-402**). |
| `BuildTools/Scripts/audit_formatter_coding_call_sites.sh` | `FORMATTER_CODING_FORMAT_STYLE.md` — `.formatter` coding sites (E-010 spike **T-404**). |
| `BuildTools/Scripts/audit_combine_done_call_sites.sh` | `COMBINE_COMPONENT.md` — `Publisher.done` call sites (E-006 spike **T-408**). |
| `BuildTools/Scripts/audit_popup_transition_call_sites.sh` | `POPUP_COMPONENT.md` — `TransitionStorage` sites (E-001 spike **T-412**). |
| `BuildTools/Scripts/audit_pond_userdefaults_call_sites.sh` | `POND_STORAGE.md` — `UserDefaultsPond(` sites (E-002 spike **T-415**). |
| `BuildTools/Scripts/audit_coding_defaults.sh` | `CodingFormatStyleDefaults` SSOT; `JSONEncoder()` / `JSONDecoder()` instantiation allowlist (T-348). |
| `BuildTools/Scripts/audit_composite_registration.sh` | FeatureFlag / ImageFetcher / Analytics composites dedupe by `id` (ADR 0004 only; not `EventsClient` — [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) § Event bus, **T-385**; ImageTransform exempt). |
| `BuildTools/Scripts/audit_registry_catalog.sh` | Pond variants: InMemory `applyWrite`; UserDefaults/Keychain `applyWriteTrappingSaveErrors`; `readValue` only on `get`; no JSON in variants — T-334–T-346; `GOVERNANCE_SUMMARY` latest green **T-748**; catalog macOS router **T-757**. |
| `BuildTools/Scripts/audit_governance_metrics.sh` | `GOVERNANCE_METRICS.md` matches live inventory totals + `TEST_CI_POLICY.md` CI test budgets. |
| `BuildTools/Scripts/audit_product_gates.sh` | `PRODUCT_GATES.md` matches P-001–P-003 SSOT docs; Sendable **T-439** routing (**T-446**); pending gate mesh **T-587–T-589**. |
| `BuildTools/Scripts/audit_audit_index.sh` | `AUDIT_INDEX.md` matches `Makefile` `audit-architecture` script list. |

Related docs: `PROGRESS.md`, `TASK_POOL.md`, `ARCHITECTURE_MAP.md`, `adr/*`.

Behavioral regression: macOS `make build` / `make test` (includes composite registration tests).