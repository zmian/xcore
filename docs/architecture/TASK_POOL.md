# Architecture optimization task pool

Tasks are independent unless marked **blocked by**. Status: `ready` | `in-progress` | `pending-confirmation` | `done`.

## Ready

Dependency **live layout** enforcement is complete (**T-174–T-195**): subfolder `+Live`, root inline `live`, host-wired clients, PushNotifications variant split, AddressSearch `Client/` nesting, registry/catalog/AGENTS SSOT (`DEPENDENCY_LAYOUT.md`, `DEPENDENCY_REGISTRY.md` § Live wiring).

Dependency **client test SSOT** is enforced (**T-198–T-208**): all **14** registry keys map to on-disk tests. **Pattern docs** (**T-209–T-220**): see `DEPENDENCY_REGISTRY.md` § layout sub-SSOT (events, root, host-wired, variant split, legacy suffix, Pond storage, supplemental tests).

Concurrency inventory is at **0** `nonisolated(unsafe)` (ADR 0006). Placement router mesh is **done** (**T-224–T-244**; [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md)).

**Active code track:** `@unchecked Sendable` reduction per [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md) (macOS green **`22860fdc`**); respect [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md). **P-002** / **P-003** block removals only — gate **documentation** mesh **closed T-587–T-594** (**T-595**). Do not add gate-routing docs without a new ADR.

**CI discipline:** Batch macOS latest-green proof commits with substantive work; avoid chaining doc-only proof pushes (see T-356–T-359) that cancel in-flight macOS runs.

**Events vs composites mesh (T-366–T-391):** closed in docs/audits — pivot to code (`UNCHECKED_SENDABLE_ROADMAP.md`) or product gates (P-002/P-003) unless a new ADR rule is required.

## Pending confirmation

| ID | Task | Question |
| --- | --- | --- |
| P-001 | Converge `AddressSearchClient` to struct client | **Done** (T-107). |
| P-002 | Remove `Date.LegacyFormatStyle` per in-file note | Any apps still depend on legacy phrasing? See [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md). |
| P-003 | `AppPhaseClient` testValue uses `.live` | Keep for integration tests or switch to `.unimplemented`? See [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md). |
| P-004 | Host-owned `UNUserNotificationCenter` delegate | OK to drop package `+LiveDelegate` after Example forwards tap/present? See [adr/0013](./adr/0013-host-notification-center-delegate.md) (**T-672**). |
| P-005 | Address search without `MKLocalSearchCompleter` | Accept async search UX replacing `observe` completer? See [adr/0014](./adr/0014-address-search-without-completer.md) (**T-676**). |

## Done

| ID | Task |
| --- | --- |
| T-001 | Governance docs + worktree setup |
| T-002 | Normalize `testValue` / `previewValue` on four dependency clients |
| T-003 | `audit_dependency_keys.sh` + CI wiring |
| T-010 | `previewValue` on AudioPlayer, RequestReview, AddressSearch, Pond |
| T-011 | ADR 0002 dependency client template |
| T-012 | Composite registration API deletion test (no removals) |
| T-015 | `CONCURRENCY_INVENTORY.md` + count audit script |
| T-013 | `audit_module_placement.sh` + ADR 0003 |
| T-014 | `AGENTS.md` architecture governance section |
| T-017 | Canonical `Unimplemented:` messages in all `Swift/Dependencies` clients |
| T-018 | Pond unimplemented messages + audit scope |
| T-020 | ENTROPY_INVENTORY + ADR 0004 composite registration; ImageFetcher init dedupe |
| T-021 | UnimplementedAnalyticsProvider + repo-wide IssueReporting ban |
| T-022 | ADR 0005 metadata/theme SSOT; ImageFetcherCompositeTests; README |
| T-023 | AUDIT_INDEX + FeatureFlag composite dedupe test + ADR 0004 exception |
| T-024 | Remove ProminentButtonStyle `#warning`; DependencyKeyDefaultsTests |
| T-025 | GOVERNANCE_SUMMARY + pasteboard dependency default test |
| T-026 | DEPENDENCY_REGISTRY + audit script |
| T-027 | Theme `cornerRadius` SSOT; `AppConstants` forwarder; library call sites |
| T-028 | `audit_layout_ssot.sh` + CI wiring |
| T-029 | Theme `defaultSpacing` / `interItemHSpacing`; SPACING_SCALE.md |
| T-030 | Freeze `s1`…`s8` + `audit_spacing_scale.sh` |
| T-031 | `audit_composite_registration.sh` (ADR 0004) |
| T-032 | `COMPONENT_INDEX.md` + `audit_component_index.sh`; registry key names |
| T-033 | `SWIFTUI_COMPONENT_INDEX.md` + audit |
| T-034 | `REGISTRY_CATALOG.md`, `adr/README.md`, `audit_audit_index.sh` |
| T-035 | `COCOA_COMPONENT_INDEX.md` + audit |
| T-036 | `Theme.listRowInsets` + `EdgeInsets.listRow` forwarder; concurrency −1 |
| T-037 | `FORMATTING_DEFAULTS.md` + freeze mask/fraction/random; concurrency −5 |
| T-038 | `LAYER_IMPORTS.md` + `audit_cocoa_swiftui_imports.sh` |
| T-039 | `CodingFormatStyleDefaults` SSOT + `audit_coding_defaults.sh` |
| T-040 | Swift/Components UIKit allowlist + unified `audit_layer_imports.sh` |
| T-041 | `HELPERS_INDEX.md` + audit |
| T-042 | `GOVERNANCE_METRICS.md` + `audit_governance_metrics.sh`; registry path check |
| T-044 | `DEPENDENCY_LAYOUT.md` + `GOVERNANCE_SUMMARY` sync |
| T-045 | `EXTENSIONS_INDEX.md` + `audit_dependency_layout.sh`; audits **19** |
| T-046 | Cocoa + SwiftUI extension indexes; audits **21** |
| T-047 | `COCOA_SUPPORTING_INDEX` + `ARCHITECTURE_MAP` sync; audits **22** |
| T-048 | `SWIFT_PROTOCOLS_INDEX` + audit; audits **23** |
| T-049 | `SWIFT_PROPERTY_WRAPPERS_INDEX` + audit; audits **24** (local; unpushed with Round 34) |
| T-050 | Skip live `LiveAddressSearchClientTests` on CI (`4f4a493f`) |
| T-051 | CI test hardening: `#if !CI` live address tests, phase timing skips, job timeouts |
| T-052 | `TEST_CI_POLICY.md` + `audit_ci_test_policy.sh` |
| T-053 | Concurrency stream tests: await collection tasks; single `AsyncStream` consumer (`1f0bfccc`) |
| T-054 | CI throughput: parallel tests, per-test allowance, longer timeouts (`452c928d`) |
| T-055 | Stream yield, `DateTests` DST, first dependency-defaults attempt (`0c9552b7`) |
| T-056 | Dependency defaults: `.test` + `withExpectedIssue` (`a1a53212`) |
| T-057 | Serialize dependency defaults suite (`1833af47`) |
| T-058 | Pasteboard default test without `UIPasteboard` (`722a220e`) |
| T-059 | CI `ripgrep` + Foundation import (`773403ff`) |
| T-060 | Audit scripts without `mapfile` (`c8512d80`) |
| T-061 | Bash 3.2-safe spacing/formatting audits (`ade46764`) |
| T-043 | Green macOS CI on #153 ([#127](https://github.com/zmian/xcore/actions/runs/46118732024) `ade46764`) |
| T-019 | Clear all tracked `#warning` in Sources/Xcore |
| T-062 | Audit scripts tolerate zero `#warning` (`rg` exit 1) |
| T-063 | Doc sync: catalogs + TEST_CI_POLICY + ADR 0001 testing notes |
| T-064 | `audit_registry_catalog.sh` + 26-audit CI gate |
| T-065 | `CompositeImageFetcher` → `LockIsolated` (concurrency 44→43) |
| T-066 | `FeatureFlag` provider registry → `LockIsolated` (concurrency 43→42) |
| T-067 | `Publisher.done` subscriber set → `LockIsolated` (concurrency 42→41) |
| T-068 | `Device` / `Screen` Combine tokens → `LockIsolated` (concurrency 41→39) |
| T-069 | `LiveAudioClient` → `LockIsolated<AVAudioPlayer?>` (concurrency 39→38) |
| T-070 | `AddressSearchResult` → `LockIsolated` MapKit completion (concurrency 38→37) |
| T-071 | `LiveAddressSearchClient.Delegate` completer → `LockIsolated` (concurrency 37→36) |
| T-072 | `supportedRegions` → `LockIsolated` static (concurrency 36→35) |
| T-073 | `ValidationRule.regex(Regex)` → `LockIsolated` capture (concurrency 35→34) |
| T-074 | `Cache` NSCache → `LockIsolated` (concurrency 34→32) |
| T-075 | `CodingFormatStyleDefaults` → `LockIsolated` + audit (concurrency 32→31) |
| T-076 | `Popup.Style` transition box (concurrency 31→30) |
| T-077 | Global Theme/Calendar/Locale/Color defaults → `LockIsolated` (30→25) |
| T-078 | UIFont/Font defaults + timing presets (25→18) |
| T-079 | Associated keys + MockAnalyticsProvider (18→0) |
| T-080 | ADR 0006 + `audit_associated_object_keys.sh` (27 audits) |
| T-081 | ENTROPY + CONCURRENCY inventory doc sync |
| T-082 | `UNCHECKED_SENDABLE_INVENTORY` + ADR 0007 + audit (28 audits, budget 20) |
| T-083 | Drop `@unchecked` on composite fetcher, mock analytics, cancel token (20→16) |
| T-084 | Timing presets + `SessionAwareCache` Sendable (16→14) |
| T-085 | `Analytics` → `LockIsolated` hub (14→13) |
| T-086 | `LiveSessionCounterClient` Sendable (13→12) |
| T-087 | `Money.Appearance` LockIsolated (12→11) |
| T-088 | `Popup.TransitionStorage` Sendable (11→10; push gated on CI) |
| T-089 | `LivePushNotificationsClient` LockIsolated (hygiene; NSObject) |
| T-090 | `AssociatedObjectKey` + CI Sendable fixes (macOS #153) |
| T-091 | Popup revert + `AssociatedObjectKey` without `Sendable` |
| T-092 | `AssociatedObjectKey` @unchecked + ImageDownloader LockIsolated |
| T-093 | AddressSearch + ValidationRule Regex CI fixes |
| T-094 | AudioPlayer + SessionCounter live Sendable CI |
| T-095 | AssociatedObjectKey pointer cast |
| T-096 | Cache, SessionAwareCache, Publisher.done CI |
| T-097 | `LiveAudioClient` `NSLock` for `AVAudioPlayer` (LockIsolated capture) |
| T-098 | `Cache` direct thread-safe `NSCache` |
| T-099 | Regex `Box` + `AddressSearchResult` `NSLock` |
| T-100 | File-scoped `RegexValidationPattern` |
| T-101 | `ThemeLayoutTests` spacing scale reset (parallel CI) |
| T-102 | `audit_theme_test_isolation.sh` + TEST_CI_POLICY (**29** audits) |
| T-103 | Green macOS CI on #153 (`1e1f7443`, build-test-lint) |
| T-104 | `DEPENDENCY_REGISTRY` AppPhase exception + `audit_dependency_keys` guard (P-003) |
| T-105 | `audit_dependency_client_shapes.sh` + ENTROPY enforcement (**30** audits) |
| T-106 | `ADDRESS_SEARCH_CLIENT.md` + conformer allowlist in shape audit |
| T-107 | P-001: `AddressSearchClient` protocol → struct; delete noop/unimplemented types |
| T-108 | Example `AddressFormReducer` closure call labels after P-001 |
| T-109 | `DATE_LEGACY_FORMAT.md` + `audit_date_legacy_format.sh` (**31** audits) |
| T-110 | `APP_PHASE_CLIENT.md` + dependency key audit cross-check (P-003) |
| T-111 | `PRODUCT_GATES.md` + `audit_product_gates.sh` (**32** audits) |
| T-112 | ADR 0008 product gates + ENTROPY enforcement row |
| T-113 | `AddressSearchResult` → `Sendable` struct (22→21 `@unchecked`) |
| T-114 | `UNCHECKED_SENDABLE_ROADMAP` + inventory audit parity |
| T-115 | `UserDefaultsPond` plain `Sendable` attempt (reverted; CI) |
| T-116 | Delete `RegexValidationPattern` attempt (reverted T-121; CI `Regex` not `Sendable`) |
| T-117 | `Publisher.done` `LockIsolated` attempt (reverted T-122; CI `AnyCancellable`) |
| T-118 | `AssociatedObjectKey` plain `Sendable` attempt (reverted; CI `UnsafeRawPointer`) |
| T-119 | `ValuePublisher` plain `Sendable` attempt (reverted; CI `CurrentValueSubject`) |
| T-120 | Revert T-118/T-119; budget **19** (`976fa8cd`) |
| T-121 | Revert T-116; restore `RegexValidationPattern`; budget **20** |
| T-122 | Revert T-117; restore `DoneSubscriberCancellables`; budget **21** |
| T-123 | `UNCHECKED_SENDABLE_CI_EVIDENCE` + `audit_unchecked_sendable_ci_holds.sh` (**33** audits) |
| T-124 | Green macOS CI on #153 (`48043ae1`, build-test-lint after T-122/T-123) |
| T-125 | ADR 0009 unchecked Sendable CI holds |
| T-126 | `AGENTS.md` + `REGISTRY_CATALOG` sync (33 audits, CI evidence) |
| T-127 | Registry audit CI evidence row + `GOVERNANCE_SUMMARY` sync |
| T-128 | `listRowInsetsFollowDefaultSpacing` Theme reset + audit (parallel CI) |
| T-129 | Theme audit script Bash 3.2 (`head -n -1` fix) |
| T-130 | Green macOS CI on #153 (`f025d663`, build-test-lint + 33 audits) |
| T-131 | `defaultSpacingForwardsToDefaultTheme` Theme reset + audit |
| T-132 | Ban `head -n -` in audit scripts via `audit_ci_test_policy.sh` |
| T-133 | Green macOS CI on #153 (`a77cbce1`) |
| T-134 | Green macOS CI on #153 (`d070fa20`, T-132 fix) |
| T-135 | Theme parallel-reset helper + audit SSOT |
| T-136 | Green macOS CI on #153 (`7dd0d122`, T-135) |
| T-137 | Theme test reset via `s5`/`s3`; audit ↔ `SPACING_SCALE.md` |
| T-138 | Green macOS CI on #153 (`d467cc82`, T-137) |
| T-139 | `Theme.init` default spacing via `s5`/`s3` + layout audit |
| T-140 | Green macOS CI on #153 (`e7062737`, T-139) |
| T-141 | ADR 0005 docs: Theme init + parallel test spacing SSOT |
| T-142 | GOVERNANCE_SUMMARY / ARCHITECTURE_MAP spacing audit sync |
| T-143 | Spacing scale audit theme-default parity + AUDIT_INDEX |
| T-144 | Green macOS CI on #153 (`4d5c42b2`, T-142–T-143) |
| T-145 | `AGENTS.md` layout spacing SSOT pointer |
| T-146 | Registry audit guards AGENTS + layout audit triple |
| T-147 | `audit_ci_test_policy` guards Theme parallel reset docs |
| T-148 | Green macOS CI on #153 (`b3ced217`, T-146–T-147) |
| T-149 | Governance SSOT cites `audit_ci_test_policy` for Theme reset |
| T-150 | `CGFloat.s3`/`s5` docs link Theme defaults + `SPACING_SCALE` |
| T-151 | Green macOS CI on #153 (`ae2eb580`, T-149–T-150) |
| T-152 | Theme spacing property docs + spacing audit guards |
| T-153 | `ThemeLayoutTests` `.serialized` + audit (parallel race) |
| T-154 | `audit_ci_test_policy` Theme serialized cross-check |
| T-155 | Serialized test suite catalog + CI policy audit |
| T-156 | Governance metrics sync with `TEST_CI_POLICY` CI budgets |
| T-157 | Registry catalog + architecture map CI test SSOT |
| T-158 | `AGENTS.md` + ADR 0005 CI test policy pointers |
| T-159 | `#if !CI` compile-excluded suite budget in metrics audits |
| T-160 | ENTROPY/registry catalog CI budget cross-links |
| T-161 | Theme layout tests use spacing scale tokens |
| T-162 | Theme layout tests: corner radius uses scale tokens |
| T-163 | Theme layout tests: scale #expect without bare points |
| T-164 | `TEST_CI_POLICY` documents theme test spacing tokens |
| T-165 | ADR 0005 theme layout test token policy |
| T-166 | P-003 vs AppPhase `@unchecked` documentation |
| T-167 | Product gate docs link enforcement audits |
| T-168 | P-001 `ADDRESS_SEARCH_CLIENT` enforcement SSOT |
| T-169 | ADR 0008 + dependency client shapes cross-audit |
| T-170 | `SessionCounterPondStorage` extract from live client |
| T-171 | Dependency layout/registry docs for session counter storage |
| T-172 | ADR 0002 live Pond storage helper pattern |
| T-173 | `SessionCounterPondStorageTests` |
| T-174 | `RequestReviewClient+Live.swift` split |
| T-175 | `audit_dependency_layout` +Live split loop (all subfolder clients) |
| T-176 | Root-level dependency clients inline-`live` policy + audit |
| T-177 | Host-wired subfolder clients (`AppMonitoring`, `AppStatus`) policy + audit |
| T-178 | `audit_dependency_client_shapes` host-wired count + layout cross-links |
| T-179 | `DEPENDENCY_REGISTRY` live wiring table + registry audit guards |
| T-180 | Registry ↔ layout live wiring doc + audit cross-links |
| T-181 | Governance catalog + summary dependency live layout SSOT |
| T-182 | `AGENTS.md` dependency placement + registry-catalog audit |
| T-183 | ADR 0002 consequences live-layout audit chain |
| T-184 | `AUDIT_INDEX` dependency layout enforcement description |
| T-185 | PushNotifications per-variant file split policy + audit |
| T-186 | Registry + ADR 0002 + AUDIT_INDEX variant-split cross-links |
| T-187 | AddressSearch nested `Client/` folder sole exception + audit |
| T-188 | `ADDRESS_SEARCH_CLIENT` nested layout + shapes audit cross-links |
| T-189 | Legacy `*Client` dependency folder suffix allowlist + audit |
| T-190 | CI skip `formatted_relative_until_era` + policy metrics sync |
| T-191 | `audit_ci_test_policy` DateTests relative-format CI guards |
| T-192 | `REGISTRY_CATALOG` runtime skip count sync (T-190) |
| T-193 | Governance summary + architecture map CI skip headline sync |
| T-194 | `AGENTS.md` runtime skip headline + ENTROPY DateTests CI row |
| T-195 | `audit_ci_test_policy` ENTROPY Date CI skip cross-link |
| T-196 | Task pool + PROGRESS dependency layout milestone note |
| T-197 | `RequestReviewClientTests` (T-174 layout) |
| T-198 | `DEPENDENCY_CLIENT_TESTS` + `audit_dependency_client_tests.sh` (**34** audits) |
| T-199 | `QRCodeClientTests`; clear `qrCode` backlog row |
| T-200 | `ImageColorClientTests`; clear `imageColor` backlog row |
| T-201 | `AudioPlayerClientTests`; clear `audioPlayer` backlog row |
| T-202 | `PushNotificationsClientTests`; clear last client test backlog row |
| T-203 | `AppStatusClientTests`; dual-path `appStatus` SSOT row |
| T-204 | Ban **Backlog** rows in `audit_dependency_client_tests.sh` |
| T-205 | `ARCHITECTURE_MAP` + `AUDIT_INDEX` client-test audit wording |
| T-206 | `REGISTRY_CATALOG` + `ENTROPY_INVENTORY` client-test rows |
| T-207 | `AppMonitoringTests`; host-wired injection coverage |
| T-208 | Ban **Exempt** and empty paths in client-test audit |
| T-209 | `EVENTS_CLIENT.md` SSOT + catalog/shapes/registry guards |
| T-210 | `EventsClientTests`; `AGENTS.md` + layout EVENTS link |
| T-211 | ADR 0002 `EventsClient` section + layout/shapes audit guards |
| T-212 | `ROOT_DEPENDENCY_CLIENTS.md` + layout audit (`OpenURLClient.live`) |
| T-213 | `HOST_WIRED_DEPENDENCY_CLIENTS.md` + layout audit guards |
| T-214 | Registry layout sub-SSOT + `ARCHITECTURE_MAP` / `AGENTS` links |
| T-215 | ADR 0002 + `GOVERNANCE_SUMMARY` root/host-wired rule rows |
| T-216 | `DEPENDENCY_SUPPLEMENTAL_TESTS` + audit (**35** audits) |
| T-217 | `VARIANT_SPLIT_CLIENTS.md` + layout/registry guards |
| T-218 | `AGENTS` supplemental + variant links; ENTROPY supplemental audit guard |
| T-219 | `LEGACY_DEPENDENCY_FOLDER_SUFFIX.md` + layout/registry guards |
| T-220 | `SESSION_COUNTER_POND_STORAGE.md` + module placement doc guard |
| T-221 | ADR 0003 + `ENTROPY_INVENTORY` Pond storage SSOT links |
| T-222 | `POND_STORAGE.md` + registry/module placement guards |
| T-223 | Registry hub `ADDRESS_SEARCH`; AGENTS Pond/Address links |
| T-224 | `COMPOSITE_REGISTRATION.md` + composite/entropy audits |
| T-225 | Component indexes link composite SSOT |
| T-226 | SwiftUI index Pond/Theme SSOT links |
| T-227 | `COMPONENT_INDEXES.md` hub + domain SSOT overlays |
| T-228 | `HELPERS_INDEX` spacing + component hub links |
| T-229 | `EXTENSION_INDEXES.md` hub + layer import links |
| T-230 | `GOVERNANCE_SUMMARY` component/extension/foundation hubs |
| T-231 | `FOUNDATION_INDEXES.md` hub |
| T-232 | `LAYOUT_INDEXES.md` placement router |
| T-233 | Layout router linked from audit/entropy/hubs |
| T-234 | Cocoa supporting index in placement router |
| T-235 | `PRODUCT_GATES` in `LAYOUT_INDEXES` |
| T-236 | `DEPENDENCY_LAYOUT` links placement router |
| T-237 | Pond/spacing/composite SSOT ↔ `LAYOUT_INDEXES` |
| T-238 | `EVENTS_CLIENT` + `LAYER_IMPORTS` router links |
| T-239 | P-002 / P-003 SSOT in `LAYOUT_INDEXES` |
| T-240 | Dependency layout sub-SSOT router mesh |
| T-241 | Formatting/coding/CI policy in placement router |
| T-242 | Inventory budgets in `LAYOUT_INDEXES` |
| T-243 | ADR 0003 ↔ placement router |
| T-244 | ADR 0002 ↔ placement router |
| T-245 | Post-mesh agent queue; Sendable roadmap as active track |
| T-246 | Delete inout associated-object overloads; audit guard |
| T-247 | ENTROPY + Cocoa index ↔ T-246 |
| T-248 | `LiveSessionCounterClient` `Sendable` struct (−1 `@unchecked`) |
| T-249 | SessionCounter `.live` `LockIsolated` holder (macOS concurrency) |
| T-250 | macOS CI evidence `329fe434` for T-248–T-249 |
| T-251 | `SessionAwareCache` `Sendable` struct (−1 `@unchecked`); E-007 doc |
| T-252 | SessionAwareCache init Task capture fix |
| T-253 | macOS CI evidence `6f51c319` for T-251–T-252 |
| T-254 | `LiveAudioClient` `Sendable` struct (−1 `@unchecked`) |
| T-255 | `FormatterCodingFormatStyle` `LockIsolated<Formatter>` (−1) |
| T-256 | `LiveAddressSearchClient` plain `Sendable` (−1) |
| T-257 | `Cache` `LockIsolated` attempt reverted (E-009) |
| T-258 | Record E-009 + reinstate `Cache` `@unchecked` |
| T-259 | Revert Formatter `LockIsolated`; record E-010 |
| T-260 | Revert Audio `Sendable` struct; E-011 + holder `.live` |
| T-261 | macOS CI evidence `cca9afc6` for T-256–T-260 |
| T-262 | Push `.live` holder attempt (reverted E-012) |
| T-264 | Revert T-262; document E-012 |
| T-265 | `DEPENDENCY_LIVE_WIRING.md` SSOT (E-007 / E-012) |
| T-266 | macOS CI evidence `3cb5269f` for T-264–T-265 |
| T-267 | Audit guard Push `.live` (E-012 enforced) |
| T-268 | E-012 AddressSearch guard + layout audit link |
| T-269 | macOS CI evidence `d8dbde07`; layout ↔ live wiring link |
| T-270 | Audit require E-007 holders (SessionCounter, Audio) |
| T-271 | `AGENTS.md` → `DEPENDENCY_LIVE_WIRING` + audit |
| T-272 | ADR 0009 ↔ E-012 + live wiring |
| T-273 | macOS CI evidence `83e13552` (T-270–272) |
| T-274 | `AUDIT_INDEX` ↔ live wiring holds |
| T-275 | E-013 stateless `.live` audit (Haptic / RequestReview) |
| T-276 | Push live `Sendable` engine + center delegate split |
| T-277 | `PUSH_NOTIFICATIONS_CLIENT.md` + layout audits |
| T-278 | macOS CI `534abea7` (T-276–T-277) |
| T-279 | `AGENTS` → `PUSH_NOTIFICATIONS_CLIENT` |
| T-280 | `AUDIO_PLAYER_CLIENT.md` + live shape audits |
| T-281 | `SESSION_COUNTER_CLIENT.md` + Sendable struct audit |
| T-282 | `STATELESS_LIVE_DEPENDENCY_CLIENTS` + governance summary mesh |
| T-283 | `ENTROPY_INVENTORY` live wiring row + audits |
| T-284 | Address search completer delegate extract + audit |
| T-285 | Platform delegate naming SSOT + macOS CI `c3216f7f` |
| T-286 | Platform delegate enforcement in `ci_holds` |
| T-287 | ADR 0010 platform live delegates |
| T-288 | Consolidate async live engine guards in `ci_holds` |
| T-289 | Shapes audit dead vars + GOVERNANCE_SUMMARY ADR 0010 |
| T-290 | **Done:** superseded by **T-555** push snapshot |
| T-291 | **Done:** superseded by **T-550** plain `AppPhase` (P-003 defaults only) |
| T-292 | AUDIT_INDEX + product gate ↔ `ci_holds` |
| T-293 | Roadmap budget-holds table |
| T-294 | `CacheNSCacheDelegate` rename |
| T-295 | Cache delegate `ci_holds` + ADR 0010 |
| T-296 | macOS CI `7b834723` (T-294–T-295) |
| T-297 | `CACHE_COMPONENT.md` + index/catalog guards |
| T-298 | `VALIDATION_COMPONENT.md` + index/catalog guards |
| T-299 | `COMBINE_COMPONENT.md` + index/catalog guards |
| T-300 | `POPUP_COMPONENT.md` + E-001 `ci_holds` |
| T-301 | `FORMATTER_CODING_FORMAT_STYLE.md` + extension index guard |
| T-302 | `POND_STORAGE` E-002 concurrency section + registry guard |
| T-303 | `SENDABLE_PRIMITIVES.md` + foundation/component links |
| T-304 | `DEPENDENCY_UNCHECKED_SENDABLE.md` hub + registry guards |
| T-305 | `PondKey.Storage` `ci_holds` + POND_STORAGE note |
| T-306 | `AGENTS` audit guard for `DEPENDENCY_UNCHECKED_SENDABLE` |
| T-307 | `UNCHECKED_SENDABLE_SSOT_MESH.md` + inventory audit guards |
| T-308 | `THEME_COMPONENT.md` + SwiftUI index guard |
| T-309 | `ANALYTICS_COMPONENT.md` + component index guard |
| T-310 | `FEATURE_FLAG_COMPONENT.md` + component index guard |
| T-311 | `UIImage_COMPONENT.md` + Cocoa index guard |
| T-312 | `COMPOSITE_SSOT_MESH.md` + composite registration guards |
| T-313 | `COMPONENT_DOMAIN_SSOT_MESH.md` + component index guards |
| T-314 | `DATA_STATUS_COMPONENT.md` + Swift/SwiftUI index guards |
| T-315 | `GOVERNANCE_SSOT_MESHES.md` + catalog guard |
| T-316 | `MONEY_COMPONENT.md` + formatting cross-link |
| T-317 | `APP_ERROR_COMPONENT.md` + index guard |
| T-318 | Five remaining Swift `*_COMPONENT.md` + mesh anti-index-only guard |
| T-319 | `HUD_COMPONENT` + `SWIZZLE_COMPONENT` + Cocoa mesh guard |
| T-320 | `WEBVIEW` / `ENVIRONMENT` / `SHEETS` SwiftUI SSOT |
| T-321 | `DEVICE_COMPONENT` + `LIST_COMPONENT` + SwiftUI deep-doc floor |
| T-322 | `BUTTON_COMPONENT` + `PAGEVIEW_COMPONENT` |
| T-323 | `LABEL` + `TOGGLE` + `READERS` SwiftUI SSOT |
| T-324 | `DynamicTextField` + `LabeledContent` + `ProgressViewStyle` |
| T-325 | SwiftUI domains **21/21** deep SSOT |
| T-326 | SwiftUI component root primitives SSOT |
| T-327 | SwiftUI extensions mesh + View+ routing |
| T-328 | Cocoa extensions SSOT mesh |
| T-329 | Swift extensions SSOT mesh |
| T-330 | `ARCHITECTURE_MAP` + metrics placement closure |
| T-331 | Swift/Cocoa component root primitive SSOT |
| T-332 | `COMPONENT_ROOT_PRIMITIVES_INDEX` hub |
| T-333 | `FATAL_ERROR_HELPERS` + InMemory Pond dedupe |
| T-334 | `PondCodableStorage` shared `set` encoding |
| T-335 | `PondCodableStorage.readValue` shared `get` decode |
| T-336 | ADR 0011 Pond Codable SSOT |
| T-337 | macOS CI proof `ec630e25` (Pond refactor) |
| T-344 | macOS CI proof `a3a9e6c4` (Pond T-338–T-346) |
| T-338 | `storesDataDirectly` + AGENTS ADR 0011 |
| T-339 | Pond variant audit: no duplicate Data checks |
| T-340 | Pond Codable SSOT doc mesh (entropy / audit index / fatal-error link) |
| T-341 | Pond `applyWrite` dedupes variant `set` switch |
| T-342 | Pond `get` uses `readValue` only (no variant `storesDataDirectly`) |
| T-343 | Pond `applyWriteTrappingSaveErrors` for UserDefaults / Keychain |
| T-345 | Pond variant contract + `GOVERNANCE_SSOT_MESHES` link |
| T-346 | Pond variant audit: no JSONEncoder/JSONDecoder |
| T-347 | Pond mesh docs + ADR 0011 range **T-334–T-346** (anti-stale T-343 cap) |
| T-348 | JSON `Encoder()` / `Decoder()` instantiation allowlist (`audit_coding_defaults.sh`) |
| T-349 | Analytics `init` `uniqued(\.id)` + composite audit |
| T-350 | Composite init-dedupe test SSOT + mesh accuracy audit |
| T-351 | macOS CI proof `366c9bff` (composite T-349–T-350) + component cross-links |
| T-352 | Composite layer docs cite init-dedupe regression tests |
| T-353 | `GOVERNANCE_SUMMARY` single composite dedupe rule (T-349–T-352) |
| T-354 | `AGENTS` + `GOVERNANCE_SSOT_MESHES` composite policy links |
| T-355 | macOS CI proof `8762599e` (composite **T-349–T-354**); summary + mesh range |
| T-356 | macOS CI proof `3340968a` (T-355 doc commit); summary latest-green |
| T-357 | `REGISTRY_CATALOG` composite range T-349–T-354 + audit |
| T-358 | macOS CI proof `2af879b6` (T-357); summary latest-green |
| T-359 | macOS CI proof `1d8647e4` (T-358); summary latest-green + batching note |
| T-360 | `LAYOUT_INDEXES` + `ENTROPY_INVENTORY` composite range T-349–T-354 |
| T-361 | macOS CI proof `7c4084c6` (T-360); batched latest-green update |
| T-362 | `ARCHITECTURE_MAP` + domain mesh composite SSOT (T-349–T-354) |
| T-363 | macOS CI proof `ebc7e3a0` (T-362); batched latest-green |
| T-364 | `COMPONENT_INDEXES` composite policy **T-349–T-354** + audit |
| T-365 | macOS CI proof `d23889b0` (T-364); batched latest-green |
| T-366 | `DEPENDENCY_REGISTRY` composite vs DI boundary **T-349–T-354** + audit |
| T-367 | `EVENTS_CLIENT` ↔ composite policy mesh closure **T-349–T-354** + audits |
| T-368 | macOS CI proof `a4d1a238` (T-366–T-367); batched latest-green |
| T-369 | `REGISTRY_CATALOG` + `APP_PHASE_CLIENT` composite/DI boundary citations |
| T-370 | macOS CI proof `dbbfe874` (T-368–T-369); batched latest-green |
| T-371 | Fix entropy event-client ADR ref; `DEPENDENCY_LAYOUT` composite boundary |
| T-372 | macOS CI proof `e470d244` (T-370–T-371); batched latest-green |
| T-373 | Fix `DEPENDENCY_REGISTRY` `appPhase` ADR 0002 citation + audit |
| T-374 | macOS CI proof `076fa9b7` (T-372–T-373); batched latest-green |
| T-375 | ADR 0002 `EventsClient` vs ADR 0004 composite boundary (**T-366**) |
| T-376 | macOS CI proof `100fbe97` (T-374–T-375); batched latest-green |
| T-377 | ADR 0004 + `LAYOUT_INDEXES` events vs composite routing |
| T-378 | macOS CI proof `b60239b7` (T-376–T-377); batched latest-green |
| T-379 | `AGENTS` + `GOVERNANCE_SUMMARY` events vs ADR 0004 rule rows |
| T-380 | macOS CI proof `5f53097f` (T-378–T-379); batched latest-green |
| T-381 | `COMPOSITE_SSOT_MESH` + `REGISTRY_CATALOG` events ADR accuracy |
| T-382 | macOS CI proof `6a6be203` (T-380–T-381); batched latest-green |
| T-383 | `ARCHITECTURE_MAP` + `GOVERNANCE_SSOT_MESHES` events vs composite |
| T-384 | macOS CI proof `7bc094d0` (T-382–T-383); batched latest-green |
| T-385 | `COMPOSITE_REGISTRATION` event bus ADR 0002 vs 0004 |
| T-386 | macOS CI proof `5e429851` (T-384–T-385); batched latest-green |
| T-387 | Dependency client test SSOT events vs ADR 0004 |
| T-388 | macOS CI proof `f5727648` (T-386–T-387); batched latest-green |
| T-389 | `AUDIT_INDEX` dependency vs composite audit scope |
| T-390 | macOS CI proof `5faccac0` (T-388–T-389); batched latest-green |
| T-391 | `ENTROPY_INVENTORY` enforcement ADR 0002 vs 0004 rows |
| T-392 | macOS CI proof `a71800d2` (T-390–T-391); batched latest-green |
| T-393 | `REGISTRY_CATALOG` events vs composites agent rule (**T-366–T-391**) |
| T-394 | macOS CI proof `3a99bbd3` (T-392–T-393); batched latest-green |
| T-395 | `adr/README` ADR 0002 vs 0004 index routing |
| T-396 | macOS CI proof `08087a94` (T-394–T-395); batched latest-green |
| T-397 | `GOVERNANCE_SUMMARY` catalog ADR 0002 vs 0004 pointer (**T-366–T-391**) |
| T-398 | macOS CI proof `36ee71c4` (T-396–T-397); batched latest-green |
| T-399 | `UNCHECKED_SENDABLE_ROADMAP` active code track (post events mesh) |
| T-400 | `CACHE_COMPONENT` call-site inventory + `audit_cache_call_sites.sh` (**36** audits) |
| T-401 | macOS CI proof pending head (T-399–T-400); batched latest-green |
| T-402 | `VALIDATION_COMPONENT` regex call-site spike + audit (**37** audits) |
| T-403 | macOS CI proof pending head (T-401–T-402); batched latest-green |
| T-404 | `FORMATTER_CODING_FORMAT_STYLE` call-site spike + audit (**38** audits) |
| T-405 | macOS CI proof pending head (T-403–T-404); batched latest-green |
| T-406 | `UNCHECKED_SENDABLE_SSOT_MESH` call-site spike wiring (**T-400–T-404**) |
| T-407 | macOS CI proof pending head (T-405–T-406); batched latest-green |
| T-408 | `COMBINE_COMPONENT` Publisher.done call-site spike (**39** audits) |
| T-409 | macOS CI proof pending head (T-407–T-408); batched latest-green |
| T-410 | Sendable component call-site spike closure (**T-400–T-408**) |
| T-411 | macOS CI proof `ce063e01` (T-409–T-410); batched latest-green |
| T-412 | `POPUP_COMPONENT` TransitionStorage spike + audit (**40** audits) |
| T-413 | macOS CI proof `5c8d9e20` + push T-412 (T-413) |
| T-414 | macOS CI proof pending head (T-412–T-413); batched latest-green |
| T-415 | `POND_STORAGE` UserDefaultsPond call-site spike (**41** audits) |
| T-416 | macOS CI proof pending head (T-414–T-415); batched latest-green |
| T-417 | Extend component spike closure to **T-400–T-415** (mesh + audits) |
| T-418 | macOS CI proof pending head (T-416–T-417); batched latest-green |
| T-419 | Sendable roadmap dependency active track (`DEPENDENCY_UNCHECKED_SENDABLE`) |
| T-420 | `LAYOUT_INDEXES` post-mesh Sendable queue (**T-419**) |
| T-421 | macOS CI proof `76fa7480` (T-418–T-420); batched latest-green |
| T-422 | `DEPENDENCY_UNCHECKED_SENDABLE` site inventory audit (**42** audits) |
| T-423 | Registry catalog T-422 cross-links |
| T-424 | macOS CI proof `e2a2932d` (T-422–T-423); batched latest-green (**42** audits) |
| T-425 | `SENDABLE_PRIMITIVES` site inventory audit (**43** audits) |
| T-426 | Registry catalog T-425 cross-links |
| T-427 | macOS CI proof `8daac5b0` (T-425–T-426); batched latest-green (**43** audits) |
| T-428 | `GOVERNANCE_SSOT_MESHES` Sendable site budgets (**T-422** / **T-425**) |
| T-429 | macOS CI proof `b431532b` (T-428); batched latest-green |
| T-430 | Sendable inventory audit wires T-422/T-425 site audits |
| T-431 | `AGENTS.md` + `GOVERNANCE_SUMMARY` site inventory routing |
| T-432 | macOS CI proof `2e363594` (T-429–T-431); batched latest-green |
| T-433 | `FOUNDATION_INDEXES` primitive site audit routing (**T-425**) |
| T-434 | `DEPENDENCY_REGISTRY` Sendable site audit routing (**T-422**) |
| T-435 | macOS CI proof `9c87ccaf` (T-432–T-434); batched latest-green |
| T-436 | `LAYOUT_INDEXES` dependency site audit routing (**T-422**) |
| T-437 | `LAYOUT_INDEXES` primitive site audit routing (**T-425**) |
| T-438 | macOS CI proof `14d59ba4` (T-435–T-437); batched latest-green |
| T-439 | `UNCHECKED_SENDABLE_INVENTORY` site bucket table |
| T-440 | macOS CI proof `4d2b447c` (T-439–T-441); batched latest-green |
| T-441 | Registry catalog T-439 inventory cross-link |
| T-442 | ADR 0007 + `ENTROPY_INVENTORY` Sendable **5+5+8** buckets |
| T-443 | macOS CI proof `c45320c9` (T-442); batched latest-green |
| T-444 | Sendable roadmap **5+5+8** + dependency site count fix |
| T-445 | macOS CI proof `cbab73b1` (T-444–T-446); batched latest-green |
| T-446 | Product gates ↔ Sendable budget **T-439** |
| T-447 | macOS CI proof `cbab73b1` (T-445 summary); batched latest-green |
| T-448 | Entropy inventory product gates ↔ Sendable **T-446** |
| T-449 | macOS CI proof `83bb8bd3` (T-448); batched latest-green |
| T-450 | P-002 SSOT Sendable coupling (**T-446**) |
| T-451 | P-003 SSOT Sendable coupling (**T-446**) |
| T-452 | macOS CI proof `12fc7826` (T-449–T-451); batched latest-green |
| T-453 | Concurrency + catalog ↔ product/Sendable **T-446** |
| T-454 | Sendable SSOT mesh ↔ **PRODUCT_GATES** (**T-446**) |
| T-455 | macOS CI proof `f563d3bc` (T-453–T-454); batched latest-green |
| T-456 | Governance SSOT mesh hub lists **PRODUCT_GATES** (**T-446**) |
| T-457 | macOS CI proof `69e40927` (T-456); batched latest-green |
| T-458 | macOS CI proof `35bad48d` (T-457 summary); batched latest-green |
| T-459 | Cache component **P-002** / **PRODUCT_GATES** (**T-446**) |
| T-460 | macOS CI proof `39c7041c` (T-458–T-459); batched latest-green |
| T-461 | Sendable mesh Cache row cites **T-459** |
| T-462 | macOS CI proof `4ba51a44` (T-460–T-461); batched latest-green |
| T-463 | macOS CI proof `fdce8cd8` (T-462 summary); latest-green pointer |
| T-464 | Sendable mesh dependency row cites **T-451** / **P-003** |
| T-465 | macOS CI proof `6fe477c3` (T-463–T-464); batched latest-green |
| T-466 | macOS CI proof `e46307ca` (T-465 summary); latest-green pointer |
| T-467 | Entropy P-002/P-003 rows cite **T-446** Sendable |
| T-468 | macOS CI proof `16ad05f1` (T-466–T-467); batched latest-green |
| T-469 | macOS CI proof `e76a00ad` (T-468 summary); latest-green pointer |
| T-470 | macOS CI proof `e0eb6ef5` (T-469); batched with **T-471** |
| T-471 | `UNCHECKED_SENDABLE_INVENTORY` ↔ **PRODUCT_GATES** (**T-446**) |
| T-472 | macOS CI proof `cf5b2ec4` (T-470–T-471); batched latest-green |
| T-473 | macOS CI proof `9746d482` (T-472); latest-green pointer |
| T-474 | Roadmap + metrics ↔ **PRODUCT_GATES** (**T-446**) |
| T-475 | macOS CI proof `32af2b09` (T-474); batched with **T-476** |
| T-476 | ADR 0007 cites product gates **T-446** |
| T-477 | ADR 0008 ↔ Sendable **T-439** / **T-446** |
| T-478 | macOS CI proof `18c19b7b` (T-475–T-477); batched latest-green |
| T-479 | macOS CI proof `70235c71` (T-477); batched with **T-480** |
| T-480 | `REGISTRY_CATALOG` ADR **0008** row |
| T-481 | macOS CI proof `dafb655b` (T-479–T-480); batched with **T-482** |
| T-482 | `AGENTS.md` **PRODUCT_GATES** (**T-446**) |
| T-483 | macOS CI proof `35c873f2` (T-481–T-482); batched with **T-484** |
| T-484 | `adr/README` ADR **0008** **T-446** blurb |
| T-485 | macOS CI proof `adb97e92` (T-483–T-484); batched with **T-486** |
| T-486 | `UNCHECKED_SENDABLE_CI_EVIDENCE` ↔ **P-002** (**T-446**) |
| T-487 | macOS CI proof `9ecff13b` (T-485–T-486); latest-green |
| T-488 | `DEPENDENCY_LIVE_WIRING` + ADR **0009** ↔ **PRODUCT_GATES** (**T-446**) |
| T-489 | macOS CI proof `41e73d06` (T-487–T-488); batched latest-green |
| T-490 | `PRODUCT_GATES` ↔ ADR **0009** / CI evidence |
| T-491 | macOS CI proof `e1eeb2de` (T-489–T-490); latest-green |
| T-492 | Declare **T-446** product/Sendable doc mesh **closed** |
| T-493 | macOS CI proof `3583d079` (T-491–T-492); latest-green |
| T-494 | `REGISTRY_CATALOG` audit count **43** (was 41) |
| T-495 | macOS CI proof `35134738` (T-493–T-494); latest-green |
| T-496 | `ARCHITECTURE_MAP` + `GOVERNANCE_SUMMARY` product gates rules row (**T-446**) |
| T-497 | macOS CI proof `6033972a` (T-494–T-496); latest-green |
| T-498 | Fix haptic impact `FeedbackStyle` wiring in `HapticFeedback+Live` |
| T-499 | macOS CI proof `54afc5ed` (T-498); latest-green |
| T-500 | Session counter single Pond count read in `requestReviewIfNeeded` |
| T-501 | macOS CI proof `0e12a031` (T-500); latest-green |
| T-502 | `requestReviewIfNeeded` on `SessionCounterPondStorage` (not `+Live`) |
| T-503 | macOS CI proof `7c0fc396` (T-502); latest-green |
| T-504 | `SessionCounterPondStorageTests` for `requestReviewIfNeeded` |
| T-505 | macOS CI proof `6ba7ea46` (T-504); latest-green |
| T-506 | `REQUEST_REVIEW_CLIENT.md` dual gate SSOT + registry/AGENTS audits |
| T-507 | Fix Pond storage review tests (`FeatureFlag.setValue`) |
| T-508 | macOS CI proof `e53ce244` (T-506–T-507); latest-green |
| T-509 | `audit_dependency_client_shapes` + supplemental test notes for review gating |
| T-510 | macOS CI proof `7020b0ff` (T-509); latest-green |
| T-511 | `HAPTIC_FEEDBACK_CLIENT.md` + impact style audit guard |
| T-512 | macOS CI proof `d5301f22` (T-511); latest-green |
| T-513 | `DEPENDENCY_PER_KEY_LIVE_SSOT` index + 44th audit script |
| T-514 | macOS CI proof `04a88431` (T-513); latest-green |
| T-515 | `GOVERNANCE_SSOT_MESHES` per-key live row; live docs **44** audits |
| T-516 | macOS CI proof `41b0f392` (T-515); latest-green |
| T-517 | Review gate negative path test + entropy/router doc links (**T-513** hub) |
| T-518 | macOS CI proof `71de1e2c` (T-517–T-523); batched latest-green |
| T-519 | `audit_module_placement` enforces T-507/T-517 Pond review tests |
| T-520 | `incrementAndRequestReviewIfNeeded` + per-key live audit guard |
| T-521 | Combined increment API test + `audit_module_placement` **T-520** guards |
| T-522 | `audit_dependency_client_shapes` **T-520** doc guard; review visit path SSOT |
| T-523 | Serialize `SessionCounterPondStorageTests` (FeatureFlag CI flake) |
| T-524 | `ENTROPY_INVENTORY` session-counter / per-key audit refs (**T-520**–**T-523**); batched with **T-518** |
| T-525 | `audit_registry_catalog` entropy rows for session-counter enforcement (**T-520**–**T-523**) |
| T-526 | macOS CI proof `ba5f7a42` (T-524–T-525); batched latest-green |
| T-527 | `audit_dependency_per_key_live_ssot` guards T-521/T-523; review client enforcement |
| T-528 | macOS CI proof `51c17f94` (T-526 + T-527); batched latest-green |
| T-529 | `GOVERNANCE_SSOT_MESHES` Pond review track + registry audit guard |
| T-530 | macOS CI proof `a2305946` (T-528 + T-529); batched latest-green |
| T-531 | macOS CI proof `a16144ee` (T-529); latest-green on head |
| T-532 | `audit_dependency_supplemental_tests` Pond index + serialized suite; `ARCHITECTURE_MAP` session/review links |
| T-533 | macOS CI proof `5c0ea106` (T-532); latest-green on head |
| T-534 | `audit_registry_catalog` supplemental T-532 + ARCHITECTURE_MAP session/review links |
| T-535 | macOS CI proof `81816d94` (T-534); latest-green on head |
| T-536 | Pond track closure in mesh hub + ENTROPY; registry guards |
| T-537 | macOS CI proof `65775346` (T-536); latest-green on head |
| T-538 | `LAYOUT_INDEXES` Pond closure queue; registry + entropy guards |
| T-539 | macOS CI proof `400642cc` (T-538); latest-green on head |
| T-540 | Sendable roadmap Pond closure + budget 18; registry guards |
| T-541 | macOS CI proof `553bf7a9` (T-540); latest-green on head |
| T-542 | ENTROPY product/Sendable row cites T-540 active track |
| T-543 | macOS CI proof `8ea0195f` (T-542); latest-green on head |
| T-544 | ADR 0012 + AppPhase module split; budget **18** (ci_holds block annotation delete) |
| T-545 | macOS CI proof `c457c27a` (T-544); latest-green on head |
| T-546 | ADR 0012 slice 1: `userInfoJSON` + payload SSOT (budget **18**) |
| T-547 | macOS CI proof `da28e756` (T-546); latest-green on head |
| T-548 | ADR 0012 slice 2: launch + open-URL JSON snapshots (budget **18**) |
| T-549 | ADR 0012 slice 3: user-activity snapshot (budget **18**) |
| T-551 | **Done:** `@Suite(.serialized)` on `MainActorTests` (parallel CI simulator mass-fail) |
| T-552 | **Done:** CI `-maximum-concurrent-test-simulator-destinations 1` (dual-clone mass-fail) |
| T-553 | **Done (superseded):** CI full serial exposed stream hangs — use T-554 |
| T-554 | **Done:** CI one parallel worker + launch URL JSON encode; green `2fecb739` |
| T-550 | **Done:** plain `AppPhase` `Sendable`; budget **17**; green `7375c878` |
| T-555 | **Done:** push open snapshot; budget **16**; green `bbaaef38` |
| T-556 | **Done:** T-555 SSOT mesh (supplemental tests + push doc/audit) |
| T-557 | **Done:** ADR 0012 closure doc mesh + variant-split layout guard |
| T-558 | **Done:** P-003 product gate SSOT after plain `AppPhase` (T-550) |
| T-559 | **Done:** hub maps cite `@unchecked` budget **16** + EVENTS_CLIENT guard |
| T-560 | **Done:** AppPhase ADR 0012 payload files in layout audit |
| T-561 | **Done:** component SSOT reduction options match budget **16** |
| T-562 | **Done:** APP_PHASE ADR 0012 closure blurb + gate audit |
| T-563 | **Done:** ADR 0012 narrative closure + stale budget doc guard |
| T-564 | **Done:** roadmap/entropy ADR 0012 closed track (**T-546–T-563**) |
| T-565 | **Done:** macOS CI proof **`8f6fc552`** (hygiene **T-556–T-564**) |
| T-566 | **Done:** dependency Sendable bucket **5→3** in catalog/mesh/ADR **0007** + audit guards; macOS proof **`4be0d283`** |
| T-567 | **Done:** **3+5+8** bucket SSOT in inventory/entropy + audit guards (ban **5+5+8**); macOS proof **`404b4c53`** |
| T-568 | **Done:** **3+5+8** in `GOVERNANCE_METRICS` + `ARCHITECTURE_MAP`; audit guards; macOS proof **`9d78da5c`** |
| T-569 | **Done:** `LAYOUT_INDEXES` + `REGISTRY_CATALOG` **3+5+8**; ban stale **18**-site mesh; macOS proof **`d7a42ea2`** |
| T-570 | **Done:** mesh hub + `UNCHECKED_SENDABLE_SSOT_MESH` + `AGENTS.md` **3+5+8**; audit guards; macOS proof **`dd4c2f49`** |
| T-571 | **Done:** dependency + primitive SSOT + `AUDIT_INDEX` **3+5+8**; site audit guards; macOS proof **`429a4131`** |
| T-572 | **Done:** component spike SSOT + `CI_EVIDENCE` **3+5+8**; registry/ci_holds guards; macOS proof **`b3189a5c`** |
| T-573 | **Done:** close **T-439** bucket doc mesh **T-566–T-572**; `DEPENDENCY_LIVE_WIRING` + entropy/roadmap guards; macOS proof **`8e131a82`** |
| T-574 | **Done:** ADR 0012 remote notification JSON → `AppPhasePayloadSnapshotEncoding`; audit guard; macOS proof **`ff46b160`** |
| T-575 | **Done:** extract `AppPhasePayloadSnapshotEncoding.swift`; layout + shapes audits; macOS proof **`cc145e4a`** |
| T-576 | **Done:** ADR 0012 encode track closure + `JSONSerialization` confinement guard; macOS proof **`4cf1cd60`** |
| T-577 | **Done:** roadmap **3+5+8** table parity (dependency **3** sites); inventory audit guards; macOS proof **`e21573ee`** |
| T-578 | **Done:** per-key delegate docs ↔ **T-422** site inventory mesh; audit guards; macOS proof **`079729be`** |
| T-579 | **Done:** Sendable SSOT mesh cites **T-578** per-key routing; registry + inventory audits; macOS proof **`5bfc38f9`** |
| T-580 | **Done:** placement routers cite **T-578** delegate mesh; `audit_registry_catalog` guards; macOS proof **`0d24d007`** |
| T-581 | **Done:** close delegate doc mesh **T-578–T-580** in roadmap + `AGENTS.md`; inventory audit; macOS proof **`841cc499`** |
| T-582 | **Done:** `DEPENDENCY_REGISTRY` Sendable row + entropy cite delegate mesh; registry audit; macOS proof **`5df350dc`** |
| T-583 | **Done:** `REGISTRY_CATALOG` + `AUDIT_INDEX` delegate mesh rows; audit guards; macOS proof **`d68ffb1d`** |
| T-584 | **Done:** `DEPENDENCY_LIVE_WIRING` + `GOVERNANCE_SUMMARY` delegate mesh; registry audit; macOS proof **`d0b08caf`** |
| T-585 | **Done:** P-002 budget **16** SSOT + mesh range **T-578–T-584** parity; product/audit guards; macOS proof **`c50702b9`** ([run 46489675730](https://github.com/zmian/xcore/actions/runs/46489675730)) |
| T-586 | **Done:** `audit_registry_catalog` GOVERNANCE_SUMMARY guards mesh **T-578–T-584** + **T-585** (anti-regression) |
| T-587 | **Done:** P-002 budget **T-585** product-gate mesh (PRODUCT_GATES, entropy, roadmap closure §); audits; macOS proof **`aa26c614`** (tree; head **`8cf40379`**) [run 46505152135](https://github.com/zmian/xcore/actions/runs/46505152135) |
| T-588 | **Done:** P-003 defaults doc mesh (**T-558** + hubs + roadmap §); audits; macOS proof **`6d28ea10`** [run 46510876669](https://github.com/zmian/xcore/actions/runs/46510876669) |
| T-589 | **Done:** Pending gate doc mesh umbrella **T-587–T-588** (PRODUCT_GATES, LAYOUT_INDEXES, roadmap); audits |
| T-590 | **Done:** Index routers (**ENTROPY**, **ARCHITECTURE_MAP**, **AUDIT_INDEX**, **REGISTRY_CATALOG**, **AGENTS**) cite mesh **T-587–T-589**; `audit_audit_index` + `audit_registry_catalog` guards |
| T-591 | **Done:** Mesh hub + roadmap § **T-589**/**T-590** + `DEPENDENCY_UNCHECKED_SENDABLE`; `audit_registry_catalog` + `audit_unchecked_sendable_inventory` guards |
| T-592 | **Done:** Layer SSOT (**CONCURRENCY**, **UNCHECKED_SENDABLE** mesh/inventory, **ADR 0008**, **LAYOUT_INDEXES**) cite mesh **T-587–T-589**; audit guards |
| T-593 | **Done:** `GOVERNANCE_METRICS` cites mesh **T-589**; `audit_governance_metrics` guard |
| T-594 | **Done:** Per-gate SSOT + ADR **0007**/**0009** + live wiring + CI evidence cite mesh **T-589**; audits |
| T-595 | **Done:** macOS proof **`22860fdc`** [run 46519577933](https://github.com/zmian/xcore/actions/runs/46519577933) for product-gate mesh **T-589–T-594** on `GOVERNANCE_SUMMARY` + roadmap |
| T-596 | **Done:** Active-track pivot — hubs cite **closed T-587–T-594**; dependency `@unchecked` code track only; audit guards |
| T-597 | **Done:** Split `LiveAddressSearchCompleterDelegate` → `AddressSearchClient+LiveDelegate.swift`; `ci_holds` + inventory audits |
| T-598 | **Done:** Split `LivePushNotificationsCenterDelegate` → `PushNotificationsClient+LiveDelegate.swift`; parity with **T-597** |
| T-599 | **Done:** Fix delegate cross-file access after push delegate split |
| T-600 | **Done:** macOS proof **`4cab0561`** [run 46528025887](https://github.com/zmian/xcore/actions/runs/46528025887) for **T-597–T-599** on `GOVERNANCE_SUMMARY` |
| T-601 | **Done:** ADR **0010** + `DEPENDENCY_LIVE_WIRING` SSOT for `+LiveDelegate` layout; `audit_registry_catalog` guards |
| T-602 | **Done:** Propagate `+LiveDelegate` mesh (ADR **0002**, `adr/README`, per-key router, `GOVERNANCE_SUMMARY`, `CACHE_COMPONENT`); `audit_registry_catalog` guards |
| T-603 | **Done:** Enforce `+LiveDelegate` layout in `audit_dependency_layout.sh`; router mesh (`AGENTS`, `LAYOUT_INDEXES`, `ARCHITECTURE_MAP`, `ENTROPY`, roadmap, ADR **0010**) |
| T-604 | **Done:** Catalog/index mesh (`DEPENDENCY_LAYOUT`, `REGISTRY_CATALOG`, `AUDIT_INDEX`); `audit_registry_catalog` + `audit_audit_index` guards |
| T-605 | **Done:** `GOVERNANCE_SSOT_MESHES` + `DEPENDENCY_REGISTRY` cite `+LiveDelegate` **T-597**–**T-604**; catalog guards |
| T-606 | **Done:** macOS proof **`f1afe414`** [run 46531112631](https://github.com/zmian/xcore/actions/runs/46531112631) for **T-601–T-604** on `GOVERNANCE_SUMMARY` |
| T-607 | **Done:** Active-track pivot — declare **+LiveDelegate** arc **closed T-597–T-606**; next code **E-011** / product gates |
| T-608 | **Done:** E-011 design queue on `AUDIO_PLAYER_CLIENT`; entropy + arch map cite **T-607**; catalog guards |
| T-610 | **Done:** Dependency Sendable hub + catalog cite **T-607**/**T-608** active track; audits |
| T-609 | **Done:** macOS proof **`e5bea2dd`** [run 46536579008](https://github.com/zmian/xcore/actions/runs/46536579008) for **T-607**–**T-610** on `GOVERNANCE_SUMMARY` |
| T-611 | **Done:** `AudioPlayerClient+LiveEngine.swift` — split E-011 engine from E-007 `+Live` wiring |
| T-612 | **Done:** `SessionCounterClient+LiveEngine.swift` — E-007 engine split; layout audit generalized |
| T-613 | **Done:** `+LiveEngine` mesh on ENTROPY / catalog / roadmap; `audit_registry_catalog.sh` guards |
| T-614 | **Done:** macOS proof **`57e7ae81`** [run 46541650184](https://github.com/zmian/xcore/actions/runs/46541650184) for **T-611**–**T-613** |
| T-615 | **Done:** `+LiveEngine` SSOT table in `DEPENDENCY_LIVE_WIRING`; hub + `GOVERNANCE_SSOT_MESHES` pivot; audits |
| T-616 | **Done:** ADR **0010** + `AGENTS.md` cross-reference E-007 `+LiveEngine` (**T-611**); audits |
| T-617 | **Done:** `DEPENDENCY_REGISTRY` + `adr/README` cite `+LiveEngine` |
| T-618 | **Done:** macOS proof **`c3bcb5da`** [run 46544694936](https://github.com/zmian/xcore/actions/runs/46544694936) for **T-615**–**T-616** |
| T-619 | **Done:** Roadmap closed arc § **T-611**–**T-618**; active track → **E-011** only |
| T-620 | **Done:** ADR **0002** documents E-007 `+LiveEngine`; `LAYOUT_INDEXES` T-619 |
| T-621 | **Done:** `DEPENDENCY_REGISTRY` live wiring table rows; `audit_dependency_registry.sh` |
| T-622 | **Done:** E-011 agent exploration gate on `AUDIO_PLAYER_CLIENT`; Sendable mesh |
| T-623 | **Done:** `DEPENDENCY_UNCHECKED_SENDABLE` active track → **T-619** / **T-622** |
| T-624 | **Done:** ADR **0009** + `REGISTRY_CATALOG` cite E-011 gate **T-622** |
| T-625 | **Done:** `AGENTS.md` + `UNCHECKED_SENDABLE_CI_EVIDENCE` route **T-622**; `audit_registry_catalog.sh` |
| T-626 | **Done:** macOS proof **`064c0070`** [run 46548047354](https://github.com/zmian/xcore/actions/runs/46548047354) — **T-622**–**T-624**; `GOVERNANCE_SUMMARY` |
| T-627 | **Done:** E-011 — plain `Sendable` `LiveAudioClient` + `@MainActor` session; budget **16→15** (**2+5+8**); audits + mesh |
| T-628 | **Done:** macOS proof **`e0391d82`** [run 46550837226](https://github.com/zmian/xcore/actions/runs/46550837226) — **T-627**; `GOVERNANCE_SUMMARY` |
| T-629 | **Done:** `LAYOUT_INDEXES` + ADR **0009** pivot post **T-628** (budget **14**, E-011 closed) |
| T-630 | **Done:** per-key router + audits post E-011 (**T-627**); next lever **T-631** (component or **P-002**) |
| T-631 | **Done:** dependency site-count mesh **3→2** post **T-627** (ADR **0007**, registry, CLIENT docs, audits) |
| T-632 | **Done:** component spike queue on roadmap (rank **1** **E-006**); mesh + audits |
| T-633 | **Done:** E-006 — per-call `DoneSubscriptionLifetime`; budget **15→14** (**2+5+7**); macOS proof **T-634** |
| T-634 | **Done:** file-scope holder + macOS proof **`bb5579c5`** [46555042458](https://github.com/zmian/xcore/actions/runs/46555042458) — **T-633** budget **14** |
| T-635 | **Done (pending macOS CI):** remove `FormatterCodingFormatStyle`; `.string` test migration; budget **14→13** (**2+5+3**) |
| T-636 | **Done:** macOS proof **`eeb86b22`** [46557974088](https://github.com/zmian/xcore/actions/runs/46557974088) — **T-635** budget **13** |
| T-637 | **Done:** remove `RegexValidationPattern` + `regex(Regex)`; budget **13→12** (**2+5+5**) |
| T-638 | **Done:** macOS proof **`69a6bf72`** [46559423941](https://github.com/zmian/xcore/actions/runs/46559423941) — **T-637** budget **12** |
| T-639 | **Done:** `Popup.Transition` token; remove `TransitionStorage`; budget **12→11** (**2+5+3**); hash fix **`ab22bd76`** |
| T-640 | **Done:** macOS proof **`ab22bd76`** [46562412760](https://github.com/zmian/xcore/actions/runs/46562412760) — **T-639** budget **10** |
| T-641 | **Done:** `UserDefaultsPond` `suiteName` backend; budget **11→10** (**2+5+3**) |
| T-642 | **Done:** macOS proof **`fd6a24b3`** [46564451156](https://github.com/zmian/xcore/actions/runs/46564451156) — **T-641** budget **10** |
| T-643 | **Done:** `KeychainAuthenticationPolicy` token; `Storage` plain `Sendable`; budget **10→9** (**2+5+2**) |
| T-644 | **Done:** macOS proof **`a23354bd`** [46566820618](https://github.com/zmian/xcore/actions/runs/46566820618) — **T-643** budget **9** |
| T-645 | **Done:** layer router docs budget **9** mesh (post **T-643**) |
| T-646 | **Done:** ADR **0007** + `CONCURRENCY_INVENTORY` budget **9**; anti-regression **T-646** audits |
| T-647 | **Done:** P-002 / dependency hub budget **9** SSOT; forbid stale **14** in audits |
| T-648 | **Done:** `CACHE_COMPONENT` rank **1** reduction **9→8** + audit; forbid stale **18→17** |
| T-649 | **Done:** closed spike docs + popup/formatter/pond audits cite **9→8** → **Cache** / **P-002** |
| T-650 | **Done:** `ARCHITECTURE_MAP` + component domain mesh cite **T-643**; audit echo/fixes |
| T-651 | **Done:** `GOVERNANCE_SUMMARY` + `LAYOUT_INDEXES` Sendable budget/mesh **9** (not stale **12** / **14**) |
| T-652 | **Done:** `FormatterCache` colocated `NSCache` — decouple **P-002** path from `Cache<…>`; audit **1** site |
| T-653 | **Done:** P-002 / entropy / roadmap mesh **T-652**; product + registry audits |
| T-654 | **Done:** `ImageMemoryCache` in `ImageFetcher+Default`; **0** production `Cache<…>`; P-002 scope narrowed |
| T-655 | **Done:** `Cache<Value: Sendable>` plain `Sendable`; budget **9→8** (**1+5+1**); macOS proof → CI |
| T-656 | **Done:** `ImageMemoryCache` drop `Sendable` (E-009c); macOS proof → CI |
| T-657 | **Done:** `FormatterCache` drop `Sendable` (E-009d); macOS proof → CI |
| T-658 | **Done:** Revert **T-655** plain `Cache` `Sendable` (E-009e); `Value: Sendable` retained; budget **8→9** (**2+5+2**); colocated cache statics; audits + mesh |
| T-659 | **Done:** macOS **`7065ed1b`** green; `GOVERNANCE_SUMMARY` latest-green |
| T-660 | **Done:** Remove `CacheNSCacheDelegate` + `willEvictValue`; budget **9→8** (**1+5+1**); mesh + audits |
| T-661 | **Done:** macOS **`63d8b60c`** green; `GOVERNANCE_SUMMARY` latest-green |
| T-662 | **Done:** Single `Date._cache` `FormatterCache` (drop duplicate `LegacyFormatStyle.cache`); ENTROPY date row budget **7** |
| T-663 | **Done:** macOS **`ed49fe31`** green; `GOVERNANCE_SUMMARY` latest-green |
| T-664 | **Reverted:** `@MainActor` `LiveAddressSearchCompleterDelegate` without `@unchecked` (E-014; macOS CI) |
| T-665 | **Done:** Revert **T-664**; document E-014; budget stays **7** |
| T-666 | **Done:** macOS **`c46522b7`** green; `GOVERNANCE_SUMMARY` latest-green |
| T-667 | **Reverted:** `@MainActor` + `@unchecked` delegate; drop `LockIsolated(completer)` (E-014) |
| T-668 | **Done:** Revert **T-667**; extend E-014 |
| T-669 | **Done:** `DEPENDENCY_PLATFORM_DELEGATE_SPIKE`; E-014 `@MainActor` forbid in `ci_holds` |
| T-670 | **Done:** latest-green **`ab4bdf3a`** post T-669 |
| T-671 | **Done:** concurrency mesh **2** colocated statics (**T-662**) |
| T-672 | **Done:** ADR **0013** + **P-004** host notification delegate gate |
| T-673 | **Done:** `PushNotificationCenterRouting` SSOT; live delegate uses it |
| T-674 | **Done:** supplemental routing test + live wiring mesh |
| T-675 | **Done:** supplemental audit + live wiring catalog enforce |
| T-676 | **Done:** ADR **0014** + **P-005** address completer gate |
| T-677 | **Done:** roadmap/catalog delegate lever mesh |
| T-678 | **Done:** latest-green **`67122f3c`** post **T-673**–**T-676** |
| T-679 | **Done:** dependency hub **P-004**/**P-005** mesh + inventory audit |
| T-680 | **Done:** latest-green **`c75cb1cb`** |
| T-681 | **Done:** ADR **0008** / CI evidence gate mesh; green **`2a2486ea`** |
| T-682 | **Done:** `foregroundAppPhase(userInfo:)` + routing test |
| T-683 | **Done:** `ci_holds` / P-004 audit for routing APIs |
| T-684 | **Done:** latest-green **`1c0d682b`** |
| T-685 | **Done:** host integration SSOT doc (**P-004**) |
| T-686 | **Done:** observe migration SSOT doc (**P-005**) |
| T-687 | **Done:** spike / per-key / registry mesh for migration SSOTs |
| T-688 | **Done:** `PRODUCT_GATES` + dependency hub link migration SSOTs |
| T-689 | **Done:** live-contract SSOT on migration docs + supplemental test mesh |
| T-690 | **Done:** `deliverOpenedAppFromNotification` live API (**P-004** prep) |
| T-691 | **Done:** supplemental test index + ADR **0013** deliver mesh |
| T-692 | **Done:** fix `Task` return type on deliver test (macOS **4d2d094f**) |
| T-693 | **Done:** fix closure call site (no `snapshot:` label; macOS **e067ce9f**) |
| T-694 | **Done:** deliver test without Swift 6 `Task` races (**015558d9**) |
| T-695 | **Done:** `registerOpenedNotificationResponseCompletion` (**P-004** prep) |
| T-696 | **Done:** `@Sendable` host completion storage (**0dfb06bf** CI) |
| T-697 | **Done:** test client init includes register completion field |
| T-698 | **Done:** serialized push tests; injected finish contract (CI flake) |
| T-711 | **Done:** push test host completion via `LockIsolated` (Swift 6; run 46628645468) |
| T-710 | **Done:** `LivePushNotificationsClient` init assigns `centerDelegate` before `self`-capturing closure (macOS build on `0b9b65ba`) |
| T-716 | **Done:** `audit_product_gates.sh` enforces AddressForm observe baseline (**P-005**) |
| T-717 | **Done:** remove push `+LiveDelegate`; host-only live; **P-004** resolved; budget **8→7**; `make audit-architecture` |
| T-718 | **Done:** post-T-717 doc mesh — ADR **0013** Accepted, `DEPENDENCY_LIVE_WIRING` / layout / delegate spike |
| T-719 | **Done:** P-005 / ADR **0014** budget mesh **7→6**; inventory push resolution note |
| T-720 | **Done:** ADR **0012** push completion row post-T-717; catalog audit |
| T-721 | **Done:** SSOT mesh / roadmap rank **1**; pushed with T-717 stack (**53e963db**) |
| T-722 | **Done:** macOS green **53e963db** / [46658350768](https://github.com/zmian/xcore/actions/runs/46658350768); governance summary proof |
| T-723 | **Done:** P-005 rank **1** mesh; ADR **0013** implemented decision text |
| T-724 | **Done:** P-005 rank **1** parity — roadmap/component SSOT + audits (**7→6** mesh) |
| T-725 | **Done:** governance summary latest-green **`7f9e2ac2`**; **T-724** pushed **`c836ce00`** |
| T-726 | **Done:** post-T-717 **1** dependency site mesh + audits (**2** → **1**) |
| T-727 | **Done:** ADR **0013** / **0014** narrative parity post push removal |
| T-728 | **Done:** `fromCompletionDisplayStrings` + mapper tests (**P-005** prep; no delegate removal) |
| T-729 | **Done:** P-005 mapper mesh — migration SSOT + product-gate audits |
| T-730 | **Done:** macOS green **`92640c54`** / [46663694328](https://github.com/zmian/xcore/actions/runs/46663694328) (**T-728**) |
| T-731 | **Done:** anti-regression audits for T-730 proof + mapper code hold |
| T-732 | **Done:** dependency hub + audit index **T-728**/**T-731** mesh |
| T-733 | **Done:** `searchResponse` + `suggestionResults` **P-005** prep (delegate unchanged) |
| T-734 | **Done:** `AddressSearchResult.fromMapItems` SSOT for suggestion rows |
| T-735 | **Done:** macOS green **`2b1fb560`** / [46676706630](https://github.com/zmian/xcore/actions/runs/46676706630) (**T-733**/**T-734**) |
| T-736 | **Done:** ADR **0014** + mesh routers cite P-005 code prep **T-733**/**T-734** |
| T-737 | **Done:** `addressSearchRequest` SSOT in live client (**P-005** prep) |
| T-738 | **Done:** macOS green **`d32758c1`** / [46685295434](https://github.com/zmian/xcore/actions/runs/46685295434) (**T-737**) |
| T-739 | **Done:** P-005 **T-737** mesh — ADR **0014**, dependency hubs, audits |
| T-740 | **Done:** P-005 router mesh — `GOVERNANCE_SSOT_MESHES`, registry, summary, supplemental tests |
| T-742 | **Done:** P-005 gate/roadmap/live-wiring cite **T-733**/**T-737** prep |
| T-743 | **Done:** `DEPENDENCY_PLATFORM_DELEGATE_SPIKE` rank **1** prep mesh |
| T-744 | **Done:** `UNCHECKED_SENDABLE_SSOT_MESH` dependency row **T-733**/**T-737** |
| T-745 | **Done:** `REGISTRY_CATALOG` + `ENTROPY_INVENTORY` P-005 prep mesh |
| T-746 | **Done:** `PROGRESS` current-focus router; fix stale budget **9** excerpt |
| T-741 | **Done:** macOS green **`56e3a891`** / [46690107891](https://github.com/zmian/xcore/actions/runs/46690107891) (**T-739**–**T-745** doc mesh) |
| T-747 | **Done:** ADR **0008** + `LAYOUT_INDEXES` P-005 observe migration router |
| T-749 | **Done:** `ARCHITECTURE_MAP` + adr/README **0014** prep mesh |
| T-748 | **Done:** macOS green **`9c90a8ef`** / [46717150183](https://github.com/zmian/xcore/actions/runs/46717150183) (**T-747**–**T-753**) |
| T-756 | **Done:** latest-green bump + audit anchors (**T-748**) |
| T-757 | **Done:** `REGISTRY_CATALOG` macOS proof router (**T-748**/**T-752**) |
| T-758 | **Done:** `AUDIT_INDEX` + `GOVERNANCE_SSOT_MESHES` macOS proof chain |
| T-759 | **Done:** `ARCHITECTURE_MAP` + `LAYOUT_INDEXES` macOS proof rows |
| T-760 | **Done:** `AGENTS.md` macOS proof verification (**T-748**/**T-752**) |
| T-761 | **Note:** run **46725489163** on **`611499c7`** **cancelled** — `gh` failure; ignore subscription **success** (**T-752**) |
| T-762 | **Done:** `ENTROPY_INVENTORY` macOS proof enforcement row |
| T-763 | **Done:** `AddressSearchResult.request()` supplemental test + audit hold |
| T-764 | **Done:** macOS green **`15954855`** / [46735301629](https://github.com/zmian/xcore/actions/runs/46735301629) (**T-763**) |
| T-750 | **Done:** retrigger push **`b01e8bdf`** after cancelled **46700706672** |
| T-751 | **Done:** PROGRESS cites CI concurrency + cancelled runs; await **T-748** |
| T-752 | **Done:** macOS proof verification SSOT (queue capacity vs compile); `ci_holds` |
| T-753 | **Done:** `AGENTS.md` P-005 observe migration router (pushed with **T-754**) |
| T-754 | **Done:** PROGRESS — CI queue note; pushed **`9c90a8ef`** |
| T-715 | **Done:** `audit_product_gates.sh` enforces Example **P-004** wiring; [run 46648994200](https://github.com/zmian/xcore/actions/runs/46648994200) |
| T-714 | **Done:** `GOVERNANCE_SUMMARY` macOS line fix; tip `58537655` |
| T-713 | **Done:** Example host notification delegate (**P-004**); [run 46640816073](https://github.com/zmian/xcore/actions/runs/46640816073) / `72cdbae7` |
| T-712 | **Done:** tip green `db7f99b9` / [run 46635616336](https://github.com/zmian/xcore/actions/runs/46635616336) |
| T-699 | **Done:** latest-green `3ed56a61` / [run 46630616790](https://github.com/zmian/xcore/actions/runs/46630616790) |
| T-706 | **Done:** supplemental audit for `AddressSearchResultTests` |
| T-700 | **Done:** `LiveConfiguration` + `live(configuration:)` host delegate opt-in (**P-004** prep) |
| T-701 | **Done:** mesh T-700 through gates, live wiring, per-key SSOT, product gate audits |
| T-702 | **Done:** `AddressSearchResult.from(completions:)` observe mapping SSOT (**P-005** prep) |
| T-703 | **Done:** `GOVERNANCE_SSOT_MESHES` cites T-700 on host integration row |
| T-704 | **Done:** per-key SSOT + registry mesh for T-702 / T-700; T-699 head note in summary |
| T-705 | **Done:** registry catalog audits; ADR 0014 / PRODUCT_GATES T-702; result unit test |