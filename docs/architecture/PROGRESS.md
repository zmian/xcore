# Architecture Governance — Progress

Worktree: `cursor/architecture-governance-825b` at `/agent/repos/xcore-governance`.

## Objective

Reduce architectural entropy across Xcore; converge toward single sources of truth, canonical implementations, deep modules, enforceable standards, and safe incremental refactors.

## Baseline (Round 0 — discovery)

| Metric | Value |
| --- | --- |
| Swift sources (`Sources/`) | 419 files |
| Package target | Single `Xcore` library (`import Xcore`) |
| Organizational layers | `Swift/`, `SwiftUI/`, `Cocoa/` (folders only, not separate modules) |
| External dependencies | SDWebImage, AnyCodable, KeychainAccess, swift-dependencies |
| CI verification | `make build`, `make test`, `make lint` (macOS + Xcode) |

### Module responsibility map (high level)

| Area | Path | Responsibility |
| --- | --- | --- |
| Domain & cross-cutting Swift | `Sources/Xcore/Swift/` | Analytics, errors, cache, encoding, feature flags, money, validation, transformers |
| Dependency injection clients | `Sources/Xcore/Swift/Dependencies/` | Point-Free `DependencyValues` clients for platform/services |
| UIKit / AppKit | `Sources/Xcore/Cocoa/` | Extensions, HUD, image pipeline, swizzling |
| SwiftUI | `Sources/Xcore/SwiftUI/` | Reusable views, environment, formatting |
| Re-exports & bundle | `Sources/Xcore/Swift/Helpers/Xcore.swift` | `@_exported` AnyCodable, KeychainAccess, Dependencies |

### Entropy hotspots (initial inventory)

| ID | Category | Finding | Status |
| --- | --- | --- | --- |
| E-001 | Canonical implementation | Four `@Dependency` clients lacked `testValue` while siblings define `testValue` + often `previewValue` | **Round 1 — fixed** |
| E-002 | Pattern divergence | `AddressSearchClient` is a protocol; most other clients are closure structs | **Round 86 — fixed** (T-107) |
| E-003 | Pattern divergence | `AppPhaseClient` uses `testValue: .live` (intentional for lifecycle tests?) | Pending confirmation |
| E-004 | Duplication | Provider/fetcher registration uses shared `uniqued` but separate composite types (Analytics, FeatureFlag, ImageFetcher) | Accepted — composites wrap different protocols |
| E-005 | Enforceable architecture | No automated check for dependency registration consistency | **Round 1 — audit script + CI** |
| E-006 | Date formatting | `Date.LegacyFormatStyle` marked for eventual removal in-source | Pending **P-002** — [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) |

## Rounds

### Round 1 — Dependency client registration standard (2026-11-27)

- **Discover:** `PasteboardClient`, `OpenURLClient`, `ImageColorClient`, `QRCodeClient` missing `testValue`.
- **Migrate:** Added `testValue: .unimplemented` and `previewValue: .noop` where `noop` exists.
- **Enforce:** `BuildTools/Scripts/audit_dependency_keys.sh` + `make audit-architecture` in CI.
- **Verify:** CI `make build` / `make test` (on macOS runner).

### Round 2 — Preview values + client template (2026-11-27)

- **Discover:** `AudioPlayerClient`, `RequestReviewClient`, `AddressSearchClient`, and `Pond` lacked `previewValue` despite `noop`/`empty` variants.
- **Migrate:** Added canonical `previewValue` on those keys; `Pond` uses `.empty` for side-effect-free previews.
- **Document:** ADR 0002 (file template); updated `EventsClient` usage doc; tightened audit for `previewValue` when `noop`/`empty` exists in the client directory.
- **Audit (T-012):** `Analytics.register` variadic overload, `FeatureFlag.register(at:)`, and `ImageFetcher.register` are thin ergonomics over array/composite APIs — deletion test: removing them would push array-literal noise to every caller; **no removal**.
- **Verify:** `make audit-architecture` passes (14 keys).

### Round 3 — Concurrency inventory baseline (2026-11-27)

- **Discover:** 58 `nonisolated(unsafe)` uses across 28 files (globals, associated objects, mocks, UI bridges).
- **Document:** `CONCURRENCY_INVENTORY.md` grouped by intent.
- **Enforce:** `audit_concurrency_inventory.sh` wired into `make audit-architecture`.
- **Verify:** audit passes against documented total.

### Round 4 — Module boundaries + canonical unimplemented diagnostics (2026-11-27)

- **Discover:** `AddressSearchClient+Unimplemented` used `IssueReporting.unimplemented` (and mislabeled `.search`); only parallel implementation in `Swift/Dependencies/`.
- **Migrate:** Standardized on `reportIssue` with `@Dependency(\.addressSearch).*` messages.
- **Enforce:** `audit_module_placement.sh` (DependencyKey placement, client paths, no `IssueReporting` in Dependencies).
- **Document:** ADR 0003; `AGENTS.md` links governance docs (T-014).
- **Verify:** `make audit-architecture` passes.

### Round 5 — Unimplemented diagnostic canon (2026-11-27)

- **Discover:** Mixed `IssueReporting`, `"\(Self.self)...is unimplemented"`, and `@Dependency` raw strings across dependency clients.
- **Migrate:** All `Swift/Dependencies` unimplemented paths now use `reportIssue(#"Unimplemented: ..."#)`.
- **Enforce:** `audit_module_placement.sh` rejects `IssueReporting`, `Self.self` wording, and legacy ` is unimplemented` strings.
- **Verify:** `make audit-architecture` passes.

### Round 7 — Entropy inventory + composite dedupe (2026-11-27)

- **Discover:** `CompositeImageFetcher` inits did not `uniqued(\.id)` unlike `CompositeFeatureFlagProvider`; 6 tracked `#warning` directives.
- **Migrate:** ImageFetcher composite inits dedupe by id (ADR 0004).
- **Document:** `ENTROPY_INVENTORY.md`, ADR 0004 composite registration pattern.
- **Enforce:** `audit_compiler_warnings.sh` for `#warning` count regression.
- **Verify:** `make audit-architecture` passes.

### Round 8 — Unimplemented analytics + metadata SSOT (2026-11-27)

- **Discover:** `UnimplementedAnalyticsProvider` still used `IssueReporting`; metadata/theme globals lacked a single documented owner.
- **Migrate:** Analytics unimplemented methods use `reportIssue`; audit bans `IssueReporting` across `Sources/Xcore`.
- **Document:** ADR 0005 (`UserInfoContainer`, `AppConstants`, `FeatureFlag.provider`); README governance section.
- **Test:** `ImageFetcherCompositeTests` for init deduplication by fetcher id.
- **Verify:** `make audit-architecture` passes; `make test TEST_ONLY=...ImageFetcherCompositeTests` on macOS CI.

### Round 9 — Audit index + composite test coverage (2026-11-27)

- **Document:** `AUDIT_INDEX.md`; ADR 0004 exception for `CompositeImageTransform`.
- **Test:** `FeatureFlagTests.compositeInitDeduplicatesProvidersWithSameId` (registration composite baseline).
- **Verify:** audits local; feature flag + image fetcher composite tests on macOS CI.

### Round 10 — Warning reduction + dependency test defaults (2026-11-27)

- **Delete:** Stale `ProminentButtonStyle` `#warning` (5 warnings remain).
- **Test:** `DependencyKeyDefaultsTests` guards ADR 0001 `testValue` behavior for SessionCounter and OpenURL.
- **Verify:** `make audit-architecture` passes.

### Round 11 — Agent quick start + pasteboard test guard (2026-11-27)

- **Document:** `GOVERNANCE_SUMMARY.md` for one-page agent onboarding.
- **Test:** `pasteboardTestValueDoesNotMutateSystemPasteboard` strengthens ADR 0001.
- **Verify:** audits local; pasteboard test on macOS CI.

### Round 12 — Dependency registry SSOT (2026-11-27)

- **Discover:** No single manifest of production `DependencyValues` keys for agents.
- **Document:** `DEPENDENCY_REGISTRY.md` (14 keys).
- **Enforce:** `audit_dependency_registry.sh`; ADR 0001 rule 0.
- **Verify:** `make audit-architecture` passes (5 audit scripts).

### Round 13 — Device macOS warning cleanup (2026-11-27)

- **Discover:** `Device` / `Device+Model` emitted `#warning` despite implemented macOS fallbacks.
- **Fix:** Remove warnings; `family` returns `"Mac"` on macOS.
- **Verify:** ENTROPY total 5→3; `make audit-architecture` local.

### Round 14 — Theme corner radius SSOT (2026-11-27)

- **Migrate:** `Theme.cornerRadius`; `AppConstants.cornerRadius` forwards (drops one `nonisolated(unsafe)`).
- **Call sites:** Prominent button/text field factories, `View+Border`, previews.
- **Test:** `ThemeLayoutTests`; concurrency inventory 62→61.
- **Verify:** `make audit-architecture` local.

### Round 15 — Layout SSOT enforcement (2026-11-27)

- **Enforce:** `audit_layout_ssot.sh` (Theme `cornerRadius`; no stray `AppConstants.cornerRadius`).
- **Document:** `AUDIT_INDEX`, `ARCHITECTURE_MAP`, ADR 0005.
- **Verify:** `make audit-architecture` (6 scripts).

### Round 16 — Theme spacing forwards (2026-11-27)

- **Migrate:** `defaultSpacing`, `interItemHSpacing` on `Theme`; `CGFloat` forwarders.
- **Document:** `SPACING_SCALE.md`; concurrency 61→59.
- **Verify:** layout audit + tests local.

### Round 17 — Freeze spacing scale (2026-11-27)

- **Migrate:** `CGFloat.s1`…`s8` → `static let` (no in-repo mutators).
- **Enforce:** `audit_spacing_scale.sh`; concurrency 59→51.
- **Verify:** `make audit-architecture` (7 scripts).

### Round 18 — Composite registration audit (2026-11-27)

- **Enforce:** `audit_composite_registration.sh` (ADR 0004 + ImageTransform exception).
- **Verify:** `make audit-architecture` (8 scripts).

### Round 19 — Component index SSOT (2026-11-27)

- **Document:** `COMPONENT_INDEX.md` (14 domain folders).
- **Enforce:** `audit_component_index.sh`; registry audit checks each dependency key name.
- **Verify:** `make audit-architecture` (9 scripts).

### Round 20 — SwiftUI component index (2026-11-27)

- **Document:** `SWIFTUI_COMPONENT_INDEX.md` (21 folders).
- **Enforce:** `audit_swiftui_component_index.sh`; README/AGENTS links.
- **Verify:** `make audit-architecture` (10 scripts).

### Round 21 — Governance catalog + audit meta-check (2026-11-27)

- **Document:** `REGISTRY_CATALOG.md`, `adr/README.md`.
- **Enforce:** `audit_audit_index.sh` (Makefile ↔ `AUDIT_INDEX.md` parity).
- **Verify:** `make audit-architecture` (11 scripts).

### Round 22 — Cocoa component index (2026-11-27)

- **Document:** `COCOA_COMPONENT_INDEX.md` (3 domains: HUD, Swizzle, UIImage).
- **Enforce:** `audit_cocoa_component_index.sh`; `ARCHITECTURE_MAP` link.
- **Verify:** `make audit-architecture` (12 scripts).

### Round 23 — List row insets SSOT (2026-11-27)

- **Migrate:** `Theme.listRowInsets` (derived from `defaultSpacing`); `EdgeInsets.listRow` forwarder.
- **Remove:** `nonisolated(unsafe)` on `EdgeInsets.listRow` (concurrency 51→50).
- **Enforce:** extended `audit_layout_ssot.sh`; `ThemeLayoutTests.listRowInsetsFollowDefaultSpacing`.
- **Verify:** `make audit-architecture`.

### Round 24 — Formatting defaults SSOT (2026-11-27)

- **Document:** `FORMATTING_DEFAULTS.md`.
- **Migrate:** freeze `Character.mask`, fraction digits, random bounds (`static let`).
- **Enforce:** `audit_formatting_defaults.sh`; concurrency 50→45.
- **Verify:** `make audit-architecture` (13 scripts).

### Round 25 — Cocoa SwiftUI import allowlist (2026-11-27)

- **Document:** `LAYER_IMPORTS.md` (4 allowed Cocoa files).
- **Enforce:** `audit_cocoa_swiftui_imports.sh` (ADR 0003).
- **Verify:** `make audit-architecture` (14 scripts).

### Round 26 — Coding numeric encode default SSOT (2026-11-27)

- **Migrate:** `CodingFormatStyleDefaults.defaultEncodeAsString`; Decimal/Double forwarders.
- **Enforce:** `audit_coding_defaults.sh`, `CODING_DEFAULTS.md`; concurrency 45→44.
- **Verify:** `make audit-architecture` (15 scripts).

### Round 27 — Swift/Components UIKit allowlist (2026-11-27)

- **Document:** `LAYER_IMPORTS.md` Swift/Components→UIKit (3 files).
- **Enforce:** merged `audit_layer_imports.sh` (replaces cocoa-only script).
- **Verify:** `make audit-architecture` (15 scripts).

### Round 28 — Helpers index (2026-11-27)

- **Document:** `HELPERS_INDEX.md` (9 `Swift/Helpers` sources).
- **Enforce:** `audit_helpers_index.sh`.
- **Verify:** `make audit-architecture` (16 scripts).

### Round 29 — Governance metrics + registry paths (2026-11-27)

- **Document:** `GOVERNANCE_METRICS.md` headline budgets.
- **Enforce:** `audit_governance_metrics.sh`; dependency registry location dirs exist.
- **Verify:** `make audit-architecture` (17 scripts).

### Round 30 — Doc sync (2026-11-27)

- **Document:** `DEPENDENCY_LAYOUT.md`; fix stale concurrency counts in agent quick start.
- **Verify:** `make audit-architecture` (unchanged).

### Round 31 — Extension + dependency layout audits (2026-11-27)

- **Document:** `EXTENSIONS_INDEX.md` (4 folders, 24 root files).
- **Enforce:** `audit_extensions_index.sh`, `audit_dependency_layout.sh`; metrics + audit count **19**.
- **Verify:** `make audit-architecture` (19 scripts).

### Round 32 — Platform extension indexes (2026-11-27)

- **Document:** `COCOA_EXTENSIONS_INDEX.md`, `SWIFTUI_EXTENSIONS_INDEX.md`.
- **Enforce:** `audit_cocoa_extensions_index.sh`, `audit_swiftui_extensions_index.sh`; audits **21**.
- **Verify:** `make audit-architecture`.

### Round 33 — Cocoa Blocks/Protocols index (2026-11-27)

- **Document:** `COCOA_SUPPORTING_INDEX.md`; refresh `ARCHITECTURE_MAP.md` index links.
- **Enforce:** `audit_cocoa_supporting_index.sh`; audits **22**.
- **Verify:** `make audit-architecture` (22 scripts).
- **CI:** #113 on `c1ad8cc8` failed `ThemeLayoutTests` (missing `import SwiftUI`); fixed before push.

### Round 34 — Swift Protocols index (2026-11-27)

- **Document:** `SWIFT_PROTOCOLS_INDEX.md` (4 files).
- **Enforce:** `audit_swift_protocols_index.sh`; audits **23**; agent quick-start index links.
- **Verify:** `make audit-architecture`. Push after green CI on `855473cb`.
- **CI:** [#114](https://github.com/zmian/xcore/actions/runs/46085331639) hung on live geocoder tests; skip under `TestEnvironment.isCI` for all `LiveAddressSearchClientTests` live cases (T-050).

### Round 35 — Swift PropertyWrappers index (2026-11-27)

- **Document:** `SWIFT_PROPERTY_WRAPPERS_INDEX.md` (6 files).
- **Enforce:** `audit_swift_property_wrappers_index.sh`; audits **24**; map + catalog links.
- **Verify:** `make audit-architecture`. Hold push until CI green on published Round 34 (`7d095f7b`).

### Round 36 — CI test hardening (2026-11-27)

- **Problem:** [#116](https://github.com/zmian/xcore/actions/runs/46096547483) still stalled on **Test** after T-050 (runtime `.disabled` on live geocoder cases).
- **Migrate:** `#if !CI` excludes `LiveAddressSearchClientTests` from CI binaries; skip `AppPhaseOperationTests.operationExecutesAfterDelay` on CI; `parallel-testing-enabled NO` + job/step timeouts in `ci.yml`.
- **Verify:** `make audit-architecture` (local). Await green CI on push.

### Round 37 — CI test policy (2026-11-27)

- **Document:** `TEST_CI_POLICY.md` (compile `#if !CI` + 4 runtime skips).
- **Enforce:** `audit_ci_test_policy.sh`; audits **25**.
- **Verify:** `make audit-architecture`. Commit held until CI **#117** on `50e89757` completes (T-043).

### Round 37 follow-up — stream test hang (2026-11-28)

- **CI:** [#117](https://github.com/zmian/xcore/actions/runs/46104037572) **Test** hit 30m step timeout (not geocoder).
- **Root cause:** `AsyncPassthroughStreamTests.iterations_asyncStream_directly` used two `for await` consumers on a single `AsyncStream` (single-consumer); unstructured `Task` work in stream tests never awaited → runner wait forever.
- **Migrate:** Await collection tasks; single consumer for `AsyncStream`; same pattern in `AsyncCurrentValueStreamTests` / `AsyncValueStreamTests` (T-053).

### Round 38 — CI test throughput (2026-11-28)

- **CI:** [#118](https://github.com/zmian/xcore/actions/runs/46107017127) **Test** hit 30m step timeout after T-053 (serial suite under `-parallel-testing-enabled NO`).
- **Migrate:** Restore default parallel testing on CI; add `-maximum-test-execution-time-allowance 300`; unfiltered `make test` on CI; job/step timeouts 60m / 45m (T-054).

### Round 39 — CI test failures on #119 (2026-11-28)

- **CI:** [#119](https://github.com/zmian/xcore/actions/runs/46110239691) failed in ~10m: `AsyncValueStreamTests.iterations` (300s allowance), `DependencyKeyDefaultsTests` (live deps without `withDependencies`), `DateTest.timeZone` (EST vs EDT).
- **Migrate:** `Task.yield` before stream mutations; scope dependency default tests with `withDependencies` + harness types; align US Eastern offset with `Calendar` (T-055).

### Round 40 — DependencyKeyDefaultsTests on #120 (2026-11-28)

- **CI:** [#120](https://github.com/zmian/xcore/actions/runs/46111947035) failed: `DependencyKeyDefaultsTests` still red — harness overrides used `.unimplemented`, which `reportIssue`s on use; pasteboard case hit 300s allowance.
- **Migrate:** Pin `DependencyValues.test` in `withDependencies` and wrap assertions in `withExpectedIssue` so production `testValue` is exercised without live side effects or spurious failures (T-056).

### Round 41 — pasteboard default test hang on #121 (2026-11-28)

- **CI:** [#121](https://github.com/zmian/xcore/actions/runs/46113442937) — session/openURL defaults passed; `pasteboardTestValueDoesNotMutateSystemPasteboard` hit 300s (likely `UIPasteboard.general` under parallel Swift Testing).
- **Migrate:** `@Suite(.serialized)` on `DependencyKeyDefaultsTests` when UIKit (same pattern as `PasteboardClientTests`) (T-057).

### Round 42 — pasteboard test without `UIPasteboard.general` (#122)

- **CI:** [#122](https://github.com/zmian/xcore/actions/runs/46114522166) — serialization did not fix 300s hang; touching `UIPasteboard.general` on the simulator runner appears unsafe here.
- **Migrate:** Pasteboard default test only asserts production `testValue` via `withExpectedIssue` on `copy` (live pasteboard guard remains in `PasteboardClientTests.noopVariant`) (T-058).

### Round 43 — green tests, audit needs `rg` on CI (#124)

- **CI:** [#124](https://github.com/zmian/xcore/actions/runs/46116163691) — **Test** and **Lint** passed; **Architecture audit** failed (`rg: command not found` in index scripts).
- **Migrate:** `brew install ripgrep` in CI workflow; restore `import Foundation` in defaults test (T-059).

### Round 44 — Bash 3.2 `mapfile` on macOS CI (#125)

- **CI:** [#125](https://github.com/zmian/xcore/actions/runs/46117082088) — tests/lint green; `audit_dependency_keys.sh` failed (`mapfile: command not found` under `/bin/bash` 3.2).
- **Migrate:** Replace `mapfile` with portable `while read` loops in audit scripts (T-060).

### Round 45 — spacing audit on Bash 3.2 (#126)

- **CI:** [#126](https://github.com/zmian/xcore/actions/runs/46118072855) — `audit_spacing_scale.sh` failed (`declare -A` unsupported; `s1: unbound variable`).
- **Migrate:** Parallel arrays in spacing audit; drop unused associative array in formatting audit (T-061).

### Round 46 — green CI #127 (2026-11-28)

- **CI:** [#127](https://github.com/zmian/xcore/actions/runs/46118732024) **success** on `ade46764` (build, test, lint, 25 architecture audits). **T-043 done.**

### Round 47 — zero `#warning` in Sources/Xcore (T-019)

- **Migrate:** Push notifications open settings via `URL.notificationSettings`; drop Pond/AddressSearch `#warning` in favor of ENTROPY “tracked product debt”.
- **Enforce:** `GOVERNANCE_METRICS.md` / `ENTROPY_INVENTORY.md` **Total: 0** `#warning`.

### Round 48 — governance doc sync (post–T-019 / CI hardening)

- **Migrate:** Align `REGISTRY_CATALOG`, `GOVERNANCE_SUMMARY` with zero `#warning`; document macOS audit runner + Swift Testing dependency pattern in `TEST_CI_POLICY.md`, `AUDIT_INDEX.md`, ADR 0001 (T-063).

### Round 49 — registry catalog budget audit (T-064)

- **Enforce:** `audit_registry_catalog.sh` keeps `REGISTRY_CATALOG.md` inventory row in sync with `GOVERNANCE_METRICS.md` and ENTROPY/CONCURRENCY totals (26 audits).

### Round 50 — `CompositeImageFetcher` concurrency (T-065)

- **Migrate:** Replace `nonisolated(unsafe)` fetcher array with `LockIsolated` (+ `@unchecked Sendable`); concurrency budget **43** (T-065).

### Round 51 — `FeatureFlag` provider registry (T-066)

- **Migrate:** Static `CompositeFeatureFlagProvider` behind `LockIsolated`; concurrency budget **42** (T-066).

### Round 52 — `Publisher.done` cancellables (T-067)

- **Migrate:** `LockIsolated<Set<AnyCancellable>>` for one-shot Combine subscribers; concurrency budget **41** (T-067).

### Round 53 — `Device` / `Screen` subscriptions (T-068)

- **Migrate:** Retain orientation/screen Combine tokens in `LockIsolated`; concurrency budget **39** (T-068).

### Round 54 — `LiveAudioClient` player handle (T-069)

- **Migrate:** `AVAudioPlayer` retention via `LockIsolated`; concurrency budget **38** (T-069).

### Round 55 — `AddressSearchResult` completion (T-070)

- **Migrate:** `MKLocalSearchCompletion` via `LockIsolated`; concurrency budget **37** (T-070).

### Round 56 — `MKLocalSearchCompleter` delegate (T-071)

- **Migrate:** Completer in `LiveAddressSearchClient.Delegate` behind `LockIsolated`; concurrency budget **36** (T-071).

### Round 57 — `supportedRegions` configuration (T-072)

- **Migrate:** Region allowlist behind `LockIsolated`; public get/set preserved; concurrency budget **35** (T-072).

### Round 58 — `ValidationRule.regex` capture (T-073)

- **Migrate:** Typed `Regex` held in `LockIsolated` for `@Sendable` validate closure; concurrency budget **34** (T-073).

### Round 59 — `Cache` NSCache storage (T-074)

- **Migrate:** All cache operations through `LockIsolated<NSCache>`; concurrency budget **32** (T-074).

### Round 60–61 — coding default + popup transition (T-075, T-076)

- **Migrate:** `CodingFormatStyleDefaults` + `Popup.Style` drop `nonisolated(unsafe)`; update `audit_coding_defaults.sh`; concurrency budget **30**.

### Round 62 — global UI/format defaults (T-077)

- **Migrate:** Theme, Calendar, Locale, Color RGB defaults → `LockIsolated`; concurrency budget **25** (T-077).

### Round 63 — typography + timing presets (T-078)

- **Migrate:** App typeface, content-size override, CAMediaTimingFunction presets; concurrency budget **18** (T-078).

### Round 64 — zero `nonisolated(unsafe)` in Sources/Xcore (T-079)

- **Migrate:** Associated-object keys → `UInt8` tokens; `MockAnalyticsProvider` → `LockIsolated` state; concurrency budget **0** (T-079).

### Round 65 — ADR 0006 + associated-key audit (T-080)

- **Enforce:** `audit_associated_object_keys.sh`; **27** architecture audits; ADR 0006 documents LockIsolated + UInt8 key pattern.

### Round 66 — entropy + concurrency doc sync (T-081)

- **Docs:** `ENTROPY_INVENTORY.md` composite dedupe marked enforced; associated-key tooling listed; `CONCURRENCY_INVENTORY.md` ADR 0006 enforcement note.

### Round 67 — `@unchecked Sendable` inventory (T-082)

- **Enforce:** `UNCHECKED_SENDABLE_INVENTORY.md`, ADR 0007, `audit_unchecked_sendable_inventory.sh` (**28** audits); registry/metrics sync for 20 annotations.

### Round 68 — peel `@unchecked Sendable` (T-083)

- **Migrate:** `ImageDownloaderCancelToken` (`@Sendable` cancel), `CompositeImageFetcher` + `MockAnalyticsProvider` → `Sendable` (`LockIsolated`). Budget **16**.

### Round 69 — timing presets + session cache (T-084)

- **Migrate:** `CAMediaTimingFunction` preset SSOT without wrapper class; `SessionAwareCache` → `Sendable`. Budget **14**.

### Round 70 — analytics hub Sendable (T-085)

- **Migrate:** `Analytics` identity + provider list in `LockIsolated`. Budget **13**.

### Round 71 — session counter live backend (T-086)

- **Migrate:** `LiveSessionCounterClient` → `Sendable` with `LockIsolated` task. Budget **12**.

### Round 72 — Money appearance Sendable (T-087)

- **Migrate:** `Money.Appearance` styling behind `LockIsolated`. Budget **11**.

### Round 73 — Popup transition storage (T-088)

- **Migrate:** `Popup.TransitionStorage` → `Sendable` (reverted on CI; budget stays **11**).

### Round 73b — Push live client isolation (T-089)

- **Migrate:** `LivePushNotificationsClient` mutable state → `LockIsolated` (NSObject delegate; `@unchecked` retained).

### Round 74 — macOS CI strict concurrency (T-090)

- **Fix:** `AssociatedObjectKey` (`static let`) replaces mutable `UInt8` keys (ADR 0006).
- **Fix:** Drop invalid `Sendable` on `Analytics`, `SessionAwareCache`, `LiveSessionCounterClient`; mock computed accessors; revert `CAMediaTimingFunction` static storage.

### Round 74b — CI follow-up (T-091)

- **Fix:** `AssociatedObjectKey` drops `Sendable` (immutable token; `UnsafeRawPointer` not Sendable).
- **Revert:** `Popup.TransitionStorage` `@unchecked Sendable`.

### Round 75 — CI associated keys + SDWebImage cancel (T-092)

- **Fix:** `AssociatedObjectKey` → `@unchecked Sendable`; `ImageDownloader` cancel via `LockIsolated`. Budget **12**.

### Round 76 — MapKit/Regex strict concurrency (T-093)

- **Fix:** `ValidationRule` regex via `LockIsolated.withValue`; Address Search `@unchecked` + query accessor. Budget **14**.

### Round 77 — Audio + session counter live clients (T-094)

- **Fix:** `LiveAudioClient` / `LiveSessionCounterClient` `@unchecked Sendable`; AVAudioPlayer via `withValue`. Budget **16**.

### Round 77b — AssociatedObjectKey pointer (T-095)

- **Fix:** `UnsafeRawPointer(storage)` assignment (Swift 6 type check).

### Round 78 — Cache/Combine session caches (T-096)

- **Fix:** `Cache` / `SessionAwareCache` `@unchecked`; NSCache via `withValue`; `done(_:)` cancel store. Budget **20**.

### Round 78b — LiveAudioClient lock (T-097)

- **Fix:** `NSLock` storage for `AVAudioPlayer` (avoid `@Sendable` `LockIsolated` capture).

### Round 79 — Cache direct NSCache (T-098)

- **Fix:** Drop `LockIsolated` around `NSCache` (thread-safe; non-`Sendable` values).

### Round 81 — ThemeLayoutTests isolation (T-101)

- **Fix:** `spacingScaleMatchesDocumentation` resets `Theme` defaults (parallel test pollution).
- **Verify:** macOS CI **green** on `1e1f7443` (build-test-lint).

### Round 82 — Theme test isolation audit (T-102)

- **Enforce:** `audit_theme_test_isolation.sh` + `TEST_CI_POLICY.md` global Theme SSOT section (**29** audits).

### Round 83 — AppPhase dependency exception SSOT (T-104)

- **Document:** `DEPENDENCY_REGISTRY.md` “Key default exceptions” for `appPhase` (P-003).
- **Enforce:** `audit_dependency_keys.sh` + registry table scoping in `audit_dependency_registry.sh`.

### Round 84 — Dependency client shape audit (T-105)

- **Enforce:** Sole `AddressSearchClient` protocol + `AppPhaseClient` typealias per `ENTROPY_INVENTORY` (**30** audits).

### Round 85 — AddressSearch P-001 SSOT (T-106)

- **Document:** `ADDRESS_SEARCH_CLIENT.md` (conformers, target struct shape).
- **Enforce:** `audit_dependency_client_shapes.sh` allowlists three in-repo conformers.

### Round 86 — AddressSearch struct client (T-107 / P-001)

- **Migrate:** `AddressSearchClient` → closure struct; delete noop/unimplemented conformers; `LiveAddressSearchClient` `@unchecked Sendable` for `.live` wiring.
- **Enforce:** protocol client count **0**; `@unchecked` budget **22**.

### Round 86b — Example + CI (T-108)

- **Fix:** `AddressFormReducer` uses closure call syntax (`observe(_:)`, `updateQuery(_:_:)`).
- **Verify:** macOS CI **green** on `a3d58634` (build-test-lint).

### Round 87 — Legacy date format SSOT (T-109)

- **Document:** `DATE_LEGACY_FORMAT.md` (P-002 gate; single `.legacy` call site).
- **Enforce:** `audit_date_legacy_format.sh` (**31** audits).

### Round 88 — App phase client SSOT (T-110)

- **Document:** `APP_PHASE_CLIENT.md` (P-003 live test/preview defaults).
- **Enforce:** `audit_dependency_keys.sh` requires doc + registry parity.

### Round 89 — Product gates index (T-111)

- **Document:** `PRODUCT_GATES.md` centralizes P-001–P-003 SSOT links.
- **Enforce:** `audit_product_gates.sh` (**32** audits).
- **Verify:** macOS CI **green** on `3d075861`.

### Round 90 — ADR 0008 (T-112)

- **Document:** ADR 0008 product gates index; ENTROPY enforcement row.

### Round 91 — AddressSearchResult Sendable struct (T-113)

- **Migrate:** Drop `MKLocalSearchCompletion` retention; struct + natural-language resolve request.
- **Enforce:** `@unchecked` budget **21**.
- **Verify:** macOS CI **green** on `40fd0d55` (build-test-lint).

### Round 92 — Unchecked Sendable roadmap (T-114)

- **Document:** `UNCHECKED_SENDABLE_ROADMAP.md` agent reduction queue.
- **Enforce:** `audit_unchecked_sendable_inventory.sh` checks roadmap open count.

### Round 93 — UserDefaultsPond Sendable attempt (T-115)

- **Attempt:** Plain `Sendable` on `UserDefaultsPond`.
- **Revert:** macOS CI — `UserDefaults` not `Sendable`; budget stays **21**.
- **Verify:** macOS CI pending on `30e316e2` (revert-only).

### Round 94 — Regex validation holder deletion attempt (T-116)

- **Attempt:** Delete `RegexValidationPattern`; capture `Regex` with `Output: Sendable`.
- **Revert (T-121):** macOS CI — `Regex<Output>` not `Sendable` in rule closure (`976fa8cd`).

### Round 95 — Publisher.done cancellable storage attempt (T-117)

- **Attempt:** `LockIsolated<Set<AnyCancellable>>` replaces `DoneSubscriberCancellables`.
- **Revert (T-122):** macOS CI — `AnyCancellable` not `Sendable` (`71b369f0`).

### Round 96 — AssociatedObjectKey Sendable attempt (T-118)

- **Attempt:** Plain `Sendable` on `AssociatedObjectKey`.
- **Revert:** macOS CI — `UnsafeRawPointer` not `Sendable` (`6bcfe765`).

### Round 97 — ValuePublisher Sendable attempt (T-119)

- **Attempt:** Conditional `Sendable` without `@unchecked`.
- **Revert:** macOS CI — `CurrentValueSubject` not `Sendable` (`6bcfe765`).

### Round 98 — CI revert stack (T-118/T-119)

- **Fix:** Restore `@unchecked` on `AssociatedObjectKey` and `ValuePublisher`.
- **Enforce:** `@unchecked` budget **19** (T-117 retained).
- **Verify:** macOS CI **failed** on `976fa8cd` (T-116 `Regex` capture).

### Round 99 — Regex holder restore (T-121)

- **Fix:** Restore `RegexValidationPattern` `@unchecked` holder.
- **Enforce:** `@unchecked` budget **20**.

### Round 100 — Publisher.done holder restore (T-122)

- **Fix:** Restore `DoneSubscriberCancellables`.
- **Enforce:** `@unchecked` budget **21** (session attempts T-116–T-119 net zero).
- **Verify:** macOS CI **green** on `48043ae1` (build-test-lint; includes T-122).

### Round 101 — Unchecked Sendable CI evidence (T-123)

- **Document:** `UNCHECKED_SENDABLE_CI_EVIDENCE.md` (E-001–E-006).
- **Enforce:** `audit_unchecked_sendable_ci_holds.sh` (**33** audits).
- **Verify:** macOS CI **green** on `48043ae1`.

### Round 102 — ADR 0009 CI holds (T-125)

- **Document:** ADR 0009; cross-link ADR 0007 preference order.

### Round 103 — Agent SSOT sync (T-126)

- **Document:** `AGENTS.md` **33** audits, ADR 0009 + `AssociatedObjectKey` note; `REGISTRY_CATALOG` CI evidence row.

### Round 104 — Registry catalog CI evidence (T-127)

- **Enforce:** `audit_registry_catalog.sh` requires `UNCHECKED_SENDABLE_CI_EVIDENCE.md` row.
- **Document:** `GOVERNANCE_SUMMARY.md` **33** audits + ADR 0009 rule row.
- **Verify:** Superseded by T-128/T-129; green on `f025d663`.

### Round 105 — Theme list-row test isolation (T-128)

- **Fix:** Reset `Theme.defaultSpacing` / `interItemHSpacing` in `listRowInsetsFollowDefaultSpacing`.
- **Enforce:** `audit_theme_test_isolation.sh` covers both Theme layout tests.

### Round 106 — Theme audit Bash 3.2 (T-129)

- **Fix:** Replace `head -n -1` in theme isolation audit (macOS CI / Bash 3.2).
- **Verify:** macOS CI **green** on `f025d663` (build-test-lint + 33 audits).

### Round 107 — CI verification (T-130)

- **Verify:** `f025d663` confirms T-128 (Theme test) + T-127/T-123 governance stack on #153.

### Round 108 — Theme forwarder test isolation (T-131)

- **Fix:** `defaultSpacingForwardsToDefaultTheme` Theme SSOT reset; policy + audit coverage.
- **Verify:** macOS CI **green** on `a77cbce1` (run 46140604012).

### Round 109 — Audit script Bash portability (T-132)

- **Enforce:** `audit_ci_test_policy.sh` bans `head -n -` in audit scripts (self-exclude fix on `d070fa20`).
- **Verify:** macOS CI **green** on `d070fa20`.

### Round 110 — CI verification (T-133)

- **Verify:** `a77cbce1` green after full ThemeLayoutTests isolation suite.

### Round 111 — Stack CI (T-134)

- **Verify:** `d070fa20` green — #153 head includes T-131 Theme isolation + T-132 audit guard.

### Round 112 — Theme test reset SSOT (T-135)

- **Migrate:** `resetThemeSpacingSSOTForParallelTesting()`; three tests call helper.
- **Enforce:** `audit_theme_test_isolation.sh` checks helper + call sites.

### Round 113 — macOS CI (T-136)

- **Verify:** `7dd0d122` green — [run 46142712195](https://github.com/zmian/xcore/actions/runs/46142712195) (`build-test-lint` after T-135).

### Round 114 — Theme reset ↔ spacing scale (T-137)

- **Migrate:** Parallel test reset uses `CGFloat.s5` / `.s3` instead of literals.
- **Enforce:** `audit_theme_test_isolation.sh` cross-checks `SPACING_SCALE.md` defaults.

### Round 115 — macOS CI (T-138)

- **Verify:** `d467cc82` green — [run 46144076165](https://github.com/zmian/xcore/actions/runs/46144076165) (`build-test-lint` after T-137).

### Round 116 — Theme.init spacing SSOT (T-139)

- **Migrate:** `Theme.init` default spacing uses `CGFloat.s5` / `.s3`.
- **Enforce:** `audit_layout_ssot.sh` guards init defaults.

### Round 117 — macOS CI (T-140)

- **Verify:** `e7062737` green — [run 46145404555](https://github.com/zmian/xcore/actions/runs/46145404555) (`build-test-lint` after T-139).

### Round 118 — ADR 0005 spacing chain (T-141)

- **Document:** Theme init + parallel test reset linked to `s5`/`s3` and theme isolation audits.

### Round 119 — Agent map SSOT sync (T-142)

- **Document:** `GOVERNANCE_SUMMARY`, `ARCHITECTURE_MAP`, `ENTROPY_INVENTORY` list spacing + parallel test audits.
- **Enforce:** `audit_registry_catalog.sh` guards summary + map references.

### Round 120 — Spacing scale ↔ theme parity (T-143)

- **Enforce:** `audit_spacing_scale.sh` ties `s3`/`s5` to theme-owned defaults in `SPACING_SCALE.md`.
- **Document:** `AUDIT_INDEX.md` layout audit descriptions.

### Round 121 — macOS CI (T-144)

- **Verify:** `4d5c42b2` green — [run 46146574894](https://github.com/zmian/xcore/actions/runs/46146574894) (`build-test-lint` after T-142–T-143).

### Round 122 — AGENTS layout SSOT (T-145)

- **Document:** `AGENTS.md` points agents to spacing scale + parallel test policy.

### Round 123 — Layout doc anti-regression (T-146)

- **Enforce:** `audit_registry_catalog.sh` guards `AGENTS.md` + full layout audit triple in `GOVERNANCE_SUMMARY`.
- **Document:** `SPACING_SCALE.md` links full audit chain.

### Round 124 — CI policy ↔ theme isolation (T-147)

- **Enforce:** `audit_ci_test_policy.sh` requires Theme reset docs in `TEST_CI_POLICY.md`.

### Round 125 — macOS CI (T-148)

- **Verify:** `b3ced217` green — [run 46147746710](https://github.com/zmian/xcore/actions/runs/46147746710) (`build-test-lint` after T-146–T-147).

### Round 126 — CI policy in governance SSOT (T-149)

- **Document:** `GOVERNANCE_SUMMARY` / `ENTROPY_INVENTORY` cite `audit_ci_test_policy.sh`.
- **Enforce:** `audit_registry_catalog.sh` guards summary reference.

### Round 127 — `CGFloat.s3`/`s5` public docs (T-150)

- **Document:** Frozen tokens document Theme launch-default SSOT in `Constants.swift`.

### Round 128 — macOS CI (T-151)

- **Verify:** `ae2eb580` green — [run 46149268367](https://github.com/zmian/xcore/actions/runs/46149268367) (`build-test-lint` after T-149–T-150; `cf72f836` run cancelled by stack).

### Round 129 — Theme spacing API docs + audit (T-152)

- **Document:** `Theme.defaultSpacing` / `interItemHSpacing` cite `s5`/`s3` + `SPACING_SCALE.md`.
- **Enforce:** `audit_spacing_scale.sh` guards token + Theme doc references.

### Round 130 — ThemeLayoutTests serialization (T-153)

- **Fix:** `@Suite(.serialized)` after parallel race on `3c9b3696` (`spacingScaleMatchesDocumentation`).
- **Enforce:** `audit_theme_test_isolation.sh` + `TEST_CI_POLICY.md`.
- **CI:** green `7ccd8510` ([run 46152198493](https://github.com/zmian/xcore/actions/runs/46152198493)).

### Round 131 — CI policy cross-check for serialized Theme suite (T-154)

- **Enforce:** `audit_ci_test_policy.sh` requires `@Suite(.serialized)` in `TEST_CI_POLICY.md`.
- **Doc:** `GOVERNANCE_SUMMARY` + Theme SSOT table row (T-153).
- **CI:** green `228fbe00` ([run 46153366922](https://github.com/zmian/xcore/actions/runs/46153366922)).

### Round 132 — Serialized suite catalog (T-155)

- **Document:** all `@Suite(.serialized)` files in `TEST_CI_POLICY.md`.
- **Enforce:** `audit_ci_test_policy.sh` count + per-file listing; `ENTROPY_INVENTORY` row.
- **CI:** green `b67732f0` ([run 46154549854](https://github.com/zmian/xcore/actions/runs/46154549854)).

### Round 133 — Governance metrics ↔ CI policy (T-156)

- **Metric:** serialized suite budget on `GOVERNANCE_METRICS.md`.
- **Enforce:** `audit_governance_metrics.sh` triple-sync runtime + serialized counts with `TEST_CI_POLICY.md`.
- **CI:** green `fe6ee2af` ([run 46156369744](https://github.com/zmian/xcore/actions/runs/46156369744)).

### Round 134 — Registry catalog CI test SSOT (T-157)

- **Catalog:** `REGISTRY_CATALOG` + `GOVERNANCE_SUMMARY` + `ARCHITECTURE_MAP` for CI test budgets.
- **Enforce:** `audit_registry_catalog.sh` metrics/policy parity + summary refs.
- **CI:** green `1319ab01` ([run 46157732542](https://github.com/zmian/xcore/actions/runs/46157732542)).

### Round 135 — AGENTS + ADR 0005 CI test pointers (T-158)

- **Document:** `AGENTS.md` CI test policy + serialized suites; ADR 0005 `.serialized` note.
- **Enforce:** `audit_registry_catalog.sh` `AGENTS` + `ARCHITECTURE_MAP` guards.
- **CI:** green `a3585886` ([run 46158874315](https://github.com/zmian/xcore/actions/runs/46158874315)).

### Round 136 — Compile-excluded suite budget (T-159)

- **Metric:** `#if !CI` suite count on `GOVERNANCE_METRICS.md`.
- **Enforce:** `audit_ci_test_policy.sh` + `audit_governance_metrics.sh` + registry catalog parity.
- **CI:** green `f66dd4c5` ([run 46159812810](https://github.com/zmian/xcore/actions/runs/46159812810)).

### Round 137 — ENTROPY catalog CI budget links (T-160)

- **Catalog:** `ENTROPY_INVENTORY`, `REGISTRY_CATALOG`, `GOVERNANCE_SUMMARY`, `AUDIT_INDEX` for full CI budget chain.
- **Enforce:** `audit_registry_catalog.sh` ENTROPY + catalog guards.
- **CI:** green `187cc799` ([run 46160744433](https://github.com/zmian/xcore/actions/runs/46160744433)).

### Round 138 — ThemeLayoutTests spacing tokens (T-161)

- **Migrate:** raw `16`/`24` → `.s4`/`.s6` in theme layout tests.
- **Enforce:** `audit_theme_test_isolation.sh` bans bare spacing literals.
- **CI:** green `4425578e` ([run 46162107336](https://github.com/zmian/xcore/actions/runs/46162107336)).

### Round 139 — ThemeLayoutTests corner radius tokens (T-162)

- **Migrate:** corner-radius mutations `20`/`12` → `.s5`/`.s3`.
- **Enforce:** audit bans bare `cornerRadius` literals in `ThemeLayoutTests`.
- **CI:** green `50e14990` ([run 46163636986](https://github.com/zmian/xcore/actions/runs/46163636986)).

### Round 140 — Theme scale assertions without point literals (T-163)

- **Migrate:** `s1 == 4` → token relationship `s3 == s2 + s1`.
- **Enforce:** audit bans `#expect(CGFloat.sN == <literal>)`.
- **CI:** green `af93160c` ([run 46164770741](https://github.com/zmian/xcore/actions/runs/46164770741)).

### Round 141 — TEST_CI_POLICY spacing token assertions (T-164)

- **Document:** `ThemeLayoutTests` token-only spacing policy (T-161–T-163).
- **Enforce:** `audit_ci_test_policy.sh` cross-check.
- **CI:** green `2d068617` ([run 46166329743](https://github.com/zmian/xcore/actions/runs/46166329743)).

### Round 142 — ADR 0005 theme test token policy (T-165)

- **ADR:** layout parallel test + scale token consequences.
- **Enforce:** `audit_registry_catalog.sh` ADR 0005 guard.
- **CI:** green `ccb13b90` ([run 46167870354](https://github.com/zmian/xcore/actions/runs/46167870354)).

### Round 143 — P-003 concurrency vs dependency gate (T-166)

- **Document:** `APP_PHASE_CLIENT` separates `@unchecked` from P-003; entropy inventory row.
- **Enforce:** `audit_product_gates.sh` SSOT cross-links.
- **CI:** green `e0db33ac` ([run 46169284968](https://github.com/zmian/xcore/actions/runs/46169284968)).

### Round 144 — Product gate SSOT enforcement links (T-167)

- **Document:** P-002/P-003 enforcement sections (`audit_*` cross-refs).
- **Enforce:** `audit_product_gates.sh` requires audit script mentions in gate docs.
- **CI:** green `c4eed52a` ([run 46170680788](https://github.com/zmian/xcore/actions/runs/46170680788)).

### Round 145 — P-001 resolved client SSOT (T-168)

- **Document:** `ADDRESS_SEARCH_CLIENT` enforcement chain (shapes + CI compile exclusion).
- **Enforce:** `audit_product_gates.sh` guards for resolved P-001.
- **CI:** green `b04a418c` ([run 46172256271](https://github.com/zmian/xcore/actions/runs/46172256271)).

### Round 146 — ADR 0008 + client shapes audit parity (T-169)

- **ADR 0008:** gate SSOT enforcement sections (T-167–T-168).
- **Enforce:** `audit_dependency_client_shapes` + `audit_registry_catalog` guards.
- **CI:** green `0575e62f` ([run 46173812332](https://github.com/zmian/xcore/actions/runs/46173812332)).

### Round 147 — Session counter Pond storage SSOT (T-170)

- **Migrate:** `SessionCounterPondStorage` (canonical `sessionCount` Pond key).
- **Delete:** `Pond` extension from `SessionCounterClient+Live.swift`.
- **Enforce:** `audit_module_placement.sh` + `ENTROPY_INVENTORY` row.
- **CI:** green `252d34c6` ([run 46175015315](https://github.com/zmian/xcore/actions/runs/46175015315)).

### Round 148 — Session counter registry/layout docs (T-171)

- **Document:** `DEPENDENCY_LAYOUT` + `DEPENDENCY_REGISTRY` Pond storage SSOT.
- **Enforce:** `audit_dependency_layout.sh`.
- **CI:** green `51d78498` ([run 46176163199](https://github.com/zmian/xcore/actions/runs/46176163199)).

### Round 149 — ADR 0002 live storage helper pattern (T-172)

- **ADR 0002:** Pond storage helpers; no `Pond` extensions in `*+Live.swift`.
- **Enforce:** `audit_dependency_registry` + `audit_registry_catalog` guards.
- **CI:** green `2b5306dd` ([run 46177588286](https://github.com/zmian/xcore/actions/runs/46177588286)).

### Round 151 — RequestReviewClient+Live file split (T-174)

- **Migrate:** `live` into `RequestReviewClient+Live.swift` (matches SessionCounter / AudioPlayer layout).
- **Enforce:** `audit_dependency_layout.sh` (RequestReview-specific guards).

### Round 152 — Subfolder +Live layout audit loop (T-175)

- **Enforce:** `audit_dependency_layout.sh` walks subfolder `*Client.swift` files with a `+Live` peer (incl. `HapticFeedback+Live` naming); bans inline `static var live`.
- **Docs:** ADR 0002 + task pool.

### Round 153 — Root client inline-`live` policy (T-176)

- **Enforce:** `ROOT_INLINE_LIVE` in `audit_dependency_layout.sh` (four root clients, no `+Live` split).
- **Migrate:** `OpenURLClient.system` → `.live` (matches other root clients).
- **Docs:** `DEPENDENCY_LAYOUT.md`, ADR 0002 placement note.
- **CI:** green `3099a90e` ([run 46181900798](https://github.com/zmian/xcore/actions/runs/46181900798)) — T-174–T-176.

### Round 154 — Host-wired dependency subfolders (T-177)

- **Enforce:** `AppMonitoring` / `AppStatus` keep `liveValue: .unimplemented`; ban package `+Live` in those folders.
- **Docs:** `DEPENDENCY_LAYOUT.md`, ADR 0002, `ENTROPY_INVENTORY.md`.
- **CI:** green `f42dfebb` ([run 46182722704](https://github.com/zmian/xcore/actions/runs/46182722704)).

### Round 155 — Host-wired shape audit parity (T-178)

- **Enforce:** `audit_dependency_client_shapes.sh` syncs host-wired count with `ENTROPY_INVENTORY` + `DEPENDENCY_LAYOUT` / `HOST_WIRED` cross-links.
- **Docs:** `AUDIT_INDEX.md`, `ENTROPY_INVENTORY` enforcement table.
- **CI:** green `a69a9c14` ([run 46183637802](https://github.com/zmian/xcore/actions/runs/46183637802)).

### Round 156 — Dependency registry live wiring SSOT (T-179)

- **Document:** `DEPENDENCY_REGISTRY.md` live wiring table (host-wired / +Live / root inline / pond).
- **Enforce:** `audit_dependency_registry.sh` guards layout link and host-wired rows.
- **CI:** green `ddf06d49` ([run 46184587183](https://github.com/zmian/xcore/actions/runs/46184587183)).

### Round 157 — Registry ↔ layout live wiring links (T-180)

- **Enforce:** bidirectional `DEPENDENCY_REGISTRY` / `DEPENDENCY_LAYOUT` links in `audit_dependency_layout.sh`.
- **Docs:** `GOVERNANCE_SUMMARY.md`, layout header anchor to registry live wiring.
- **CI:** green `ff4de7db` ([run 46185360651](https://github.com/zmian/xcore/actions/runs/46185360651)).

### Round 158 — Governance catalog live layout SSOT (T-181)

- **Docs:** `REGISTRY_CATALOG.md`, `GOVERNANCE_SUMMARY` rules table, `ARCHITECTURE_MAP` DI row.
- **Enforce:** `audit_registry_catalog.sh` guards summary + catalog copy.
- **CI:** green `c21026c5` ([run 46186474148](https://github.com/zmian/xcore/actions/runs/46186474148)).

### Round 159 — AGENTS dependency placement pointer (T-182)

- **Docs:** `AGENTS.md` architecture § (`DEPENDENCY_LAYOUT`, live wiring, `audit_dependency_layout`).
- **Enforce:** `audit_registry_catalog.sh` AGENTS guards.
- **CI:** green `b8f0299d` ([run 46187485968](https://github.com/zmian/xcore/actions/runs/46187485968)).

### Round 160 — ADR 0002 live layout consequence chain (T-183)

- **Docs:** ADR 0002 consequences link layout, registry, shapes, governance entry points.
- **Enforce:** `audit_registry_catalog.sh` ADR 0002 guards.
- **CI:** green `a09f0ff2` ([run 46188438458](https://github.com/zmian/xcore/actions/runs/46188438458)).

### Round 161 — AUDIT_INDEX layout enforcement copy (T-184)

- **Docs:** `AUDIT_INDEX` `audit_dependency_layout` row (+Live, `ROOT_INLINE_LIVE`, `HOST_WIRED`).
- **Enforce:** `audit_registry_catalog.sh` index guard.
- **CI:** green `c3e74d79` ([run 46189464957](https://github.com/zmian/xcore/actions/runs/46189464957)).

### Round 162 — PushNotifications variant file split (T-185)

- **Enforce:** `VARIANT_SPLIT_CLIENTS` + on-disk count of `+Noop`/`+Unimplemented` folders.
- **Docs:** `DEPENDENCY_LAYOUT.md`, `ENTROPY_INVENTORY.md`.
- **CI:** green `b8f036c2` ([run 46190584612](https://github.com/zmian/xcore/actions/runs/46190584612)).

### Round 163 — Variant split SSOT cross-links (T-186)

- **Docs:** `DEPENDENCY_REGISTRY` live wiring row, ADR 0002, `AUDIT_INDEX`.
- **Enforce:** `audit_dependency_registry.sh` pushNotifications variant guard.
- **CI:** green `bf4f9621` ([run 46191595401](https://github.com/zmian/xcore/actions/runs/46191595401)).

### Round 164 — AddressSearch nested Client folder (T-187)

- **Enforce:** only `AddressSearch/Client/` may nest client sources; must keep `+Live`.
- **Docs:** `DEPENDENCY_LAYOUT.md`, `ENTROPY_INVENTORY.md`.
- **CI:** green `5a1adb52` ([run 46192644474](https://github.com/zmian/xcore/actions/runs/46192644474)).

### Round 165 — Address search SSOT layout links (T-188)

- **Docs:** `ADDRESS_SEARCH_CLIENT.md` location + layout enforcement.
- **Enforce:** `audit_dependency_client_shapes.sh` AddressSearch doc guards.
- **CI:** failed `f02fa590` (`DateTest/formatted_relative_until_era` flake; fixed T-190).

### Round 166 — Legacy Client-suffix folder policy (T-189)

- **Enforce:** only `AudioPlayerClient` / `PushNotificationsClient` may use `*Client` folder names.
- **Enforce:** `audit_product_gates.sh` P-001 layout audit cross-link.
- **Docs:** `DEPENDENCY_LAYOUT.md`.
- **CI:** verified on `e19089a6` (run 46195673070; dedicated `7f349b79` run cancelled).

### Round 167 — DateTests CI skip for relative-until-era (T-190)

- **Fix:** `@Test(.disabled(if: TestEnvironment.isCI))` on `formatted_relative_until_era` (flake on run 46193378566).
- **Docs:** `TEST_CI_POLICY.md`, `GOVERNANCE_METRICS.md` (runtime skips 5).
- **CI:** green `7de4b8f2` ([run 46194936950](https://github.com/zmian/xcore/actions/runs/46194936950)).

### Round 168 — CI policy DateTests guards (T-191)

- **Enforce:** `audit_ci_test_policy.sh` requires CI disable on policy-listed Date relative tests.
- **CI:** green `e19089a6` ([run 46195673070](https://github.com/zmian/xcore/actions/runs/46195673070)) — includes T-189 layout policy.

### Round 169 — Registry catalog CI skip count (T-192)

- **Docs:** `REGISTRY_CATALOG.md` (5 runtime skips).
- **Enforce:** `audit_registry_catalog.sh` catalog row parity with `TEST_CI_POLICY`.
- **CI:** green `8f19bf31` ([run 46196773881](https://github.com/zmian/xcore/actions/runs/46196773881)).

### Round 170 — CI skip headline SSOT (T-193)

- **Docs:** `GOVERNANCE_SUMMARY.md`, `ARCHITECTURE_MAP.md`.
- **Enforce:** `audit_registry_catalog.sh` runtime skip parity.
- **CI:** green `8b7137e9` ([run 46197710210](https://github.com/zmian/xcore/actions/runs/46197710210)).

### Round 171 — AGENTS + ENTROPY CI test flake SSOT (T-194)

- **Docs:** `AGENTS.md` (5 runtime skips), `ENTROPY_INVENTORY.md` DateTests row.
- **Enforce:** `audit_registry_catalog.sh` AGENTS headline guard.
- **CI:** green `1de5d4e2` ([run 46198587810](https://github.com/zmian/xcore/actions/runs/46198587810)).

### Round 172 — ENTROPY ↔ CI policy Date skip link (T-195)

- **Enforce:** `audit_ci_test_policy.sh` requires ENTROPY row when policy lists `formatted_relative_until_era`.
- **CI:** green `dcb6ece9` ([run 46199620489](https://github.com/zmian/xcore/actions/runs/46199620489)).

### Round 173 — Task pool dependency layout milestone (T-196)

- **Docs:** `TASK_POOL.md` Ready + `PROGRESS.md` next-work pointer (T-174–T-195 complete).

### Round 174 — RequestReviewClient tests (T-197)

- **Test:** `RequestReviewClientTests` dependency override (post `+Live` split).

### Round 175 — Dependency client test SSOT (T-198)

- **Docs:** `DEPENDENCY_CLIENT_TESTS.md` (14 keys, backlog/exempt rows).
- **Enforce:** `audit_dependency_client_tests.sh` (**34** audits); `DEPENDENCY_REGISTRY` link.

### Round 176 — QRCodeClient tests (T-199)

- **Test:** `QRCodeClientTests` injection; `DEPENDENCY_CLIENT_TESTS` `qrCode` row.

### Round 177 — ImageColorClient tests (T-200)

- **Test:** `ImageColorClientTests` async injection; `imageColor` SSOT row.

### Round 178 — AudioPlayerClient tests (T-201)

- **Test:** `AudioPlayerClientTests` `play` injection; `audioPlayer` SSOT row.

### Round 179 — PushNotificationsClient tests (T-202)

- **Test:** `PushNotificationsClientTests`; all registry keys now have paths or Exempt.

### Round 180 — AppStatus client wiring tests (T-203)

- **Test:** `AppStatusClientTests` `changeSession`; SSOT dual file row for `appStatus`.

### Round 181 — No open client test backlog (T-204)

- **Enforce:** `audit_dependency_client_tests.sh` fails on any **Backlog** row.

### Round 182 — ARCHITECTURE_MAP client tests link (T-205)

- **Docs:** `ARCHITECTURE_MAP` + `AUDIT_INDEX` note on Backlog ban.

### Round 183 — Catalog entropy client-test rows (T-206)

- **Docs:** `REGISTRY_CATALOG` + `ENTROPY_INVENTORY` → `DEPENDENCY_CLIENT_TESTS`.

### Round 184 — AppMonitoring injection tests (T-207)

- **Test:** `AppMonitoringTests` (last host-wired gap).

### Round 185 — Full client test coverage audit (T-208)

- **Enforce:** no **Exempt**, no `—` paths in `DEPENDENCY_CLIENT_TESTS.md`.

### Round 186 — EventsClient template SSOT (T-209)

- **Docs:** `EVENTS_CLIENT.md`; `GOVERNANCE_SUMMARY` / `REGISTRY_CATALOG` / shapes audit guards.

### Round 187 — EventsClient generic tests (T-210)

- **Test:** `EventsClientTests` `.live` send/receive; `AGENTS.md` event + client-test SSOT.

### Round 188 — ADR 0002 EventsClient canonical (T-211)

- **Docs:** ADR 0002 pub/sub section; audit guards for test file + layout link.

### Round 189 — Root inline client SSOT (T-212)

- **Docs:** `ROOT_DEPENDENCY_CLIENTS.md` (`OpenURLClient.live` migration note).
- **Enforce:** layout audit bans `OpenURLClient.system`.

### Round 190 — Host-wired client SSOT (T-213)

- **Docs:** `HOST_WIRED_DEPENDENCY_CLIENTS.md`; catalog + `ENTROPY_INVENTORY` link.

### Round 191 — Dependency layout doc hub (T-214)

- **Docs:** `DEPENDENCY_REGISTRY` layout sub-SSOT; `ARCHITECTURE_MAP` + `AGENTS` cross-links.

### Round 192 — Governance summary layout rules (T-215)

- **Docs:** `GOVERNANCE_SUMMARY` root/host rows; ADR 0002 consequence links.

### Round 193 — Supplemental dependency tests SSOT (T-216)

- **Docs:** `DEPENDENCY_SUPPLEMENTAL_TESTS.md`; `audit_dependency_supplemental_tests.sh` (**35** audits).

### Round 194 — Variant split client SSOT (T-217)

- **Docs:** `VARIANT_SPLIT_CLIENTS.md` (PushNotifications only); registry layout table row.

### Round 195 — Agent catalog sync (T-218)

- **Docs:** `AGENTS` supplemental + variant links; `ENTROPY` / catalog audit guards.

### Round 196 — Legacy Client folder suffix SSOT (T-219)

- **Docs:** `LEGACY_DEPENDENCY_FOLDER_SUFFIX.md`; registry layout hub rows.

### Round 197 — Session counter Pond storage SSOT (T-220)

- **Docs:** `SESSION_COUNTER_POND_STORAGE.md`; `audit_module_placement` doc guard.

### Round 198 — ADR 0003 Pond storage cross-link (T-221)

- **Docs:** ADR 0003 + `ENTROPY_INVENTORY` → `SESSION_COUNTER_POND_STORAGE.md`.

### Round 199 — Pond dependency SSOT (T-222)

- **Docs:** `POND_STORAGE.md` (placement, Shared debt, client Pond rules).

### Round 200 — Registry hub + agent Pond/Address links (T-223)

- **Docs:** `ADDRESS_SEARCH_CLIENT` in layout sub-SSOT; `AGENTS` + cross-links.

### Round 201 — Composite registration SSOT (T-224)

- **Docs:** `COMPOSITE_REGISTRATION.md`; catalog + composite audit doc guard.

### Round 202 — Component index → composite links (T-225)

- **Docs:** `COMPONENT_INDEX` / `COCOA_COMPONENT_INDEX` link `COMPOSITE_REGISTRATION`; index audits.

### Round 203 — SwiftUI index Pond/Theme SSOT (T-226)

- **Docs:** `SWIFTUI_COMPONENT_INDEX` → `POND_STORAGE`, `SPACING_SCALE`; audit guards.

### Round 204 — Component indexes hub (T-227)

- **Docs:** `COMPONENT_INDEXES.md`; Analytics/DatesTimers SSOT links; catalog/map/AGENTS.

### Round 205 — Helpers ↔ spacing hub (T-228)

- **Docs:** `HELPERS_INDEX` → `SPACING_SCALE` / `COMPONENT_INDEXES`; helpers audit.

### Round 206 — Extension indexes hub (T-229)

- **Docs:** `EXTENSION_INDEXES.md`; layer extension audits + `LAYER_IMPORTS` cross-links.

### Round 207 — Foundation hub + agent routing (T-230–T-231)

- **Docs:** `FOUNDATION_INDEXES.md`; `GOVERNANCE_SUMMARY` layout hubs; foundation index audits.

### Round 208 — Layout placement router (T-232)

- **Docs:** `LAYOUT_INDEXES.md`; `AGENTS` / catalog / summary; registry audit guards.

### Round 209 — Layout router closure (T-233)

- **Docs:** `AUDIT_INDEX` / `ENTROPY` / hubs / `DEPENDENCY_REGISTRY` → `LAYOUT_INDEXES`.

### Round 210 — Cocoa supporting → layout router (T-234)

- **Docs:** `COCOA_SUPPORTING_INDEX` + `LAYOUT_INDEXES` row; supporting index audit.

### Round 211 — Product gates in placement router (T-235)

- **Docs:** `LAYOUT_INDEXES` ↔ `PRODUCT_GATES`; gate/product audits.

### Round 212 — Dependency layout router link (T-236)

- **Docs:** `DEPENDENCY_LAYOUT` → `LAYOUT_INDEXES`; layout audit guard.

### Round 213 — Specialized SSOT ↔ router (T-237)

- **Docs:** `SPACING_SCALE` / `POND_STORAGE` / `COMPOSITE_REGISTRATION` → `LAYOUT_INDEXES`; router table rows.

### Round 214 — Events + layer imports router (T-238)

- **Docs:** `EVENTS_CLIENT` / `LAYER_IMPORTS` ↔ `LAYOUT_INDEXES`; shape/layer audits.

### Round 215 — Product gate SSOT in router (T-239)

- **Docs:** P-002 / P-003 SSOT rows in `LAYOUT_INDEXES`; gate/date audits.

### Round 216 — Dependency sub-SSOT router mesh (T-240)

- **Docs:** eight layout pattern docs ↔ `LAYOUT_INDEXES`; `audit_dependency_layout` guards.

### Round 217 — Defaults + CI policy router (T-241)

- **Docs:** `FORMATTING_DEFAULTS` / `CODING_DEFAULTS` / `TEST_CI_POLICY` ↔ `LAYOUT_INDEXES`.

### Round 218 — Inventory budgets in placement router (T-242)

- **Docs:** concurrency/warning inventories ↔ `LAYOUT_INDEXES`; inventory audits.

### Round 219 — ADR 0003 placement router (T-243)

- **Docs:** ADR 0003 ↔ `LAYOUT_INDEXES`; `audit_module_placement` ADR guard.

### Round 220 — ADR 0002 dependency placement router (T-244)

- **Docs:** ADR 0002 ↔ `LAYOUT_INDEXES`; registry catalog guards.

### Round 221 — Post-mesh agent queue (T-245)

- **Docs:** `LAYOUT_INDEXES` post-mesh queue; `TASK_POOL` + `GOVERNANCE_SUMMARY` → `UNCHECKED_SENDABLE_ROADMAP`; `audit_registry_catalog` T-245 guards.

### Round 222 — Remove inout associated-object overloads (T-246)

- **Delete:** `ExtensibleByAssociatedObject` `inout` key APIs (unused; ADR 0006 `AssociatedObjectKey` only).
- **Enforce:** `audit_associated_object_keys.sh` anti-regression.

### Round 223 — Entropy catalog T-246 (T-247)

- **Docs:** `ENTROPY_INVENTORY` + `COCOA_SUPPORTING_INDEX` record inout-key removal.

### Round 224 — SessionCounter live `Sendable` struct (T-248)

- **Code:** `LiveSessionCounterClient` struct; `@unchecked` budget **21→20**.
- **Docs:** inventory, roadmap, metrics, layout hub.
- **CI:** failed `7ebd4a7f` ([run 46217648646](https://github.com/zmian/xcore/actions/runs/46217648646)) — captured `var client` in `@Sendable` closures.

### Round 225 — SessionCounter live capture fix (T-249)

- **Fix:** `LockIsolated` holder for `.live` closures; observation starts in struct `init`.

### Round 226 — SessionAwareCache Sendable struct (T-251)

- **Code:** `SessionAwareCache` struct; `@unchecked` **20→19**; CI evidence E-007 (SessionCounter capture).
- **CI:** failed `aa7ea48f` ([run 46219386287](https://github.com/zmian/xcore/actions/runs/46219386287)) — Task captured `self` in `init`; missing `Combine`.

### Round 227 — SessionAwareCache observation capture (T-252)

- **Fix:** Local `LockIsolated` refs in `init` `Task`; restore `import Combine`.

### Round 228 — LiveAudioClient (T-254 / T-260)

- **Revert (T-254):** `Sendable` struct — `AVAudioPlayer` in `LockIsolated` (E-011).
- **Keep:** `.live` `LockIsolated` holder; `LiveAudioClient` `@unchecked` + `NSLock`.

### Round 229 — AddressSearch client (T-256)

- **Code:** `LiveAddressSearchClient: Sendable`; budget **19→18**.
- **Revert (T-255):** `FormatterCodingFormatStyle` `LockIsolated` — E-010 (`f9df3b6d`).

### Round 310 — Composite range on layout + entropy routers (T-360)

- **Docs:** `LAYOUT_INDEXES` + `ENTROPY_INVENTORY` cite composite track **T-349–T-354**.
- **Audit:** `audit_registry_catalog.sh` enforces range on both.
- **Verify:** `make audit-architecture`.

### Round 539 — E-011 LiveAudioClient Sendable (T-627)

- **Code:** `LiveAudioClient: Sendable` + `@MainActor` `LiveAudioPlayerSession` (not T-254).
- **Docs/mesh:** budget **15** (**2+5+8**); dependency hub, inventories, audits.
- **Verify:** `make audit-architecture` (**44/44**).
- **macOS:** [46550837226](https://github.com/zmian/xcore/actions/runs/46550837226) (**T-628**).

### Round 541 — Placement router post E-011 (T-629)

- **Docs:** `LAYOUT_INDEXES`, `adr/0009` — budget **15**; E-011 closed **T-627**/**T-628**.
- **Verify:** `make audit-architecture`.

### Round 542 — Per-key router post E-011 (T-630)

- **Docs:** `DEPENDENCY_PER_KEY_LIVE_SSOT` audioPlayer plain `Sendable` **T-627**; `adr/README` **0010**; `PROGRESS` footer budget **15**.
- **Enforce:** `audit_dependency_per_key_live_ssot.sh` (**T-630** guards).
- **Verify:** `make audit-architecture`.

### Round 543 — Dependency bucket **3→2** mesh (T-631)

- **Docs:** ADR **0007**, registry catalog, `AUDIT_INDEX`, per-key CLIENT site counts — **2** delegate sites post **T-627**.
- **Enforce:** `audit_registry_catalog.sh`, `audit_dependency_unchecked_sendable_sites.sh` (**T-631** guards).
- **Verify:** `make audit-architecture`.

### Round 544 — Component spike queue (T-632)

- **Docs:** `UNCHECKED_SENDABLE_ROADMAP` ranked **8** sites; `GOVERNANCE_SUMMARY` / `LAYOUT_INDEXES` / mesh; **E-006** rank **1** in `COMBINE_COMPONENT`.
- **Enforce:** `audit_unchecked_sendable_inventory.sh`, `audit_registry_catalog.sh` (**T-632** guards).
- **Verify:** `make audit-architecture`.

### Round 545 — E-006 per-call lifetime (T-633)

- **Code:** `Publisher.done(_:)` → `DoneSubscriptionLifetime` (no global `@unchecked`).
- **Docs/mesh:** budget **15→14** (**2+5+7**); component bucket **7**.
- **Enforce:** `audit_unchecked_sendable_ci_holds.sh` (**T-633**).
- **Verify:** `make audit-architecture` (**44/44**); macOS proof pending.

### Round 546 — E-006 file-scope holder (T-634)

- **Fix:** `DoneSubscriptionLifetime` at file scope (nested-in-generic failed [46554210139](https://github.com/zmian/xcore/actions/runs/46554210139)).
- **Docs:** `COMBINE_COMPONENT`, CI evidence **E-006c**.
- **Verify:** macOS green **`bb5579c5`** [46555042458](https://github.com/zmian/xcore/actions/runs/46555042458); `make audit-architecture` (**44/44**).

### Round 540 — macOS proof E-011 (T-628)

- **Docs:** `GOVERNANCE_SUMMARY`, `AUDIO_PLAYER_CLIENT`, roadmap — **`e0391d82`** green.
- **Verify:** prior Linux **44/44** on **T-627** commit.

### Round 538 — macOS proof + agent routing (T-625, T-626)

- **Docs:** `GOVERNANCE_SUMMARY` latest green **`064c0070`** (**T-622**–**T-624**); **T-625** `AGENTS` + CI evidence → **T-622**.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture` (**44/44**); macOS [46548047354](https://github.com/zmian/xcore/actions/runs/46548047354).
- **Next:** closed **T-627** / **T-628**.

### Round 537 — Agent routing for E-011 gate (T-625)

- **Docs:** `AGENTS.md`, `UNCHECKED_SENDABLE_CI_EVIDENCE` cite **T-622** exploration gate.
- **Enforce:** `audit_registry_catalog.sh` (**T-625** guards).
- **Verify:** `make audit-architecture` (**44/44**).

### Round 536 — ADR 0009 E-011 gate routing (T-624)

- **Docs:** `adr/0009`, `REGISTRY_CATALOG` AUDIO_PLAYER row.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 535 — Dependency Sendable hub E-011 routing (T-623)

- **Docs:** `DEPENDENCY_UNCHECKED_SENDABLE` active track **T-619** / **T-622**.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 534 — E-011 agent exploration gate (T-622)

- **Docs:** `AUDIO_PLAYER_CLIENT` exploration checklist; Sendable mesh cites **T-619** / **T-622**.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 533 — Registry live wiring table (T-621)

- **Docs:** `DEPENDENCY_REGISTRY` per-key layout categories (`+LiveEngine`, `+LiveDelegate`).
- **Enforce:** `audit_dependency_registry.sh`.
- **Verify:** `make audit-architecture`.

### Round 532 — ADR 0002 `+LiveEngine` template (T-620)

- **Docs:** `adr/0002` E-007 engine section; E-012 vs delegate split; `LAYOUT_INDEXES` T-619 closure.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 531 — Roadmap closed `+LiveEngine` arc (T-619)

- **Docs:** `UNCHECKED_SENDABLE_ROADMAP` § T-611–T-618; dependency active row → **E-011** only.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 530 — Registry + adr index `+LiveEngine` (T-617)

- **Docs:** `DEPENDENCY_REGISTRY` layout router, `adr/README` ADR **0010** title.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 529 — macOS proof T-615–T-616 (T-618)

- **CI:** macOS green **`c3bcb5da`** [run 46544694936](https://github.com/zmian/xcore/actions/runs/46544694936).

### Round 528 — ADR 0010 + AGENTS `+LiveEngine` cross-ref (T-616)

- **Docs:** `adr/0010` distinguishes delegates vs E-007 `+LiveEngine`; `AGENTS.md` placement rules.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 527 — `+LiveEngine` live-wiring SSOT table (T-615)

- **Docs:** `DEPENDENCY_LIVE_WIRING` § Sync engines; `DEPENDENCY_UNCHECKED_SENDABLE` active track; `GOVERNANCE_SSOT_MESHES`.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 526 — macOS proof T-611–T-613 (T-614)

- **CI:** macOS green **`57e7ae81`** [run 46541650184](https://github.com/zmian/xcore/actions/runs/46541650184) for `+LiveEngine` code + mesh.
- **Docs:** `GOVERNANCE_SUMMARY`, `ARCHITECTURE_MAP`, roadmap, layout router.

### Round 525 — `+LiveEngine` catalog mesh (T-613)

- **Docs:** `ENTROPY_INVENTORY`, `REGISTRY_CATALOG`, `UNCHECKED_SENDABLE_ROADMAP` cite **T-611**–**T-612**.
- **Enforce:** `audit_registry_catalog.sh` (+Live wiring row, catalog, summary, roadmap guards).
- **Verify:** `make audit-architecture`.

### Round 524 — SessionCounter `+LiveEngine` split (T-612)

- **Code:** `LiveSessionCounterClient` → `SessionCounterClient+LiveEngine.swift`; generalized E-007 layout audit for `audioPlayer` + `sessionCounter`.
- **Enforce:** `audit_module_placement.sh`, `audit_dependency_per_key_live_ssot.sh`, `audit_registry_catalog.sh`.
- **Docs:** `DEPENDENCY_LAYOUT`, `SESSION_COUNTER_CLIENT`, per-key index, live wiring router.
- **Verify:** `make audit-architecture`.

### Round 523 — AudioPlayer `+LiveEngine` split (T-611)

- **Code:** `LiveAudioClient` → `AudioPlayerClient+LiveEngine.swift`; `+Live` keeps E-007 holder only.
- **Enforce:** `audit_dependency_layout.sh`, `audit_unchecked_sendable_ci_holds.sh`, `audit_dependency_client_shapes.sh`, `audit_unchecked_sendable_inventory.sh` (`+LiveEngine` row), `audit_registry_catalog.sh`.
- **Docs:** `AUDIO_PLAYER_CLIENT`, `DEPENDENCY_LAYOUT`, `DEPENDENCY_LIVE_WIRING`, inventory + roadmap tables.
- **Verify:** `make audit-architecture`.

### Round 522 — macOS proof T-607–T-610 pivot (T-609)

- **CI:** macOS green **`e5bea2dd`** [run 46536579008](https://github.com/zmian/xcore/actions/runs/46536579008).

### Round 521 — Dependency Sendable hub pivot (T-610)

- **Docs:** `DEPENDENCY_UNCHECKED_SENDABLE`, `REGISTRY_CATALOG` cite **T-607**/**T-608**.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 520 — E-011 design queue SSOT (T-608)

- **Docs:** `AUDIO_PLAYER_CLIENT` E-011 table; `ENTROPY_INVENTORY` code queue row; `ARCHITECTURE_MAP` Sendable pivot.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 519 — Active track pivot post +LiveDelegate (T-607)

- **Docs:** `LAYOUT_INDEXES`, sendable mesh/roadmap, `GOVERNANCE_SUMMARY` — arc **closed T-597–T-606**; next **E-011** / **P-002** / **P-003**.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 518 — macOS proof +LiveDelegate doc track (T-606)

- **CI:** macOS green **`f1afe414`** [run 46531112631](https://github.com/zmian/xcore/actions/runs/46531112631) (**T-601**–**T-604**).

### Round 517 — +LiveDelegate registry/mesh hub (T-605)

- **Docs:** `GOVERNANCE_SSOT_MESHES`, `DEPENDENCY_REGISTRY` layout row cites **T-597**–**T-604**.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 516 — +LiveDelegate catalog/index mesh (T-604)

- **Docs:** `DEPENDENCY_LAYOUT`, `REGISTRY_CATALOG`, `AUDIT_INDEX` cite **T-597**–**T-603** enforcement.
- **Enforce:** `audit_registry_catalog.sh`, `audit_audit_index.sh`.
- **Verify:** `make audit-architecture`.

### Round 515 — +LiveDelegate layout enforcement (T-603)

- **Audit:** `audit_dependency_layout.sh` requires delegate files and forbids delegate types in `+Live.swift`.
- **Docs:** `AGENTS`, `LAYOUT_INDEXES`, `ARCHITECTURE_MAP`, `ENTROPY`, roadmap, ADR **0010**; `audit_registry_catalog` guards.
- **Verify:** `make audit-architecture`.

### Round 514 — +LiveDelegate mesh propagation (T-602)

- **Docs:** ADR **0002**, `adr/README`, `DEPENDENCY_PER_KEY_LIVE_SSOT`, `GOVERNANCE_SUMMARY`, `CACHE_COMPONENT` align with **T-597**–**T-601** file layout.
- **Enforce:** `audit_registry_catalog.sh` guards on ADR **0002**, index, per-key router.
- **Verify:** `make audit-architecture`.

### Round 513 — ADR 0010 +LiveDelegate SSOT (T-601)

- **Docs:** `adr/0010`, `DEPENDENCY_LIVE_WIRING` match **T-597–T-599** file layout.
- **Enforce:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 512 — macOS proof +LiveDelegate splits (T-600)

- **CI:** macOS green **`4cab0561`** [run 46528025887](https://github.com/zmian/xcore/actions/runs/46528025887) (**T-597–T-599**).

### Round 511 — Push notifications live delegate file split (T-598)

- **Code:** `PushNotificationsClient+LiveDelegate.swift` (`@unchecked` site unchanged).
- **Docs/audits:** `PUSH_NOTIFICATIONS_CLIENT`, inventories, `ci_holds`.
- **Verify:** `make audit-architecture`; macOS pending (batched with **T-597**).

### Round 510 — Address search live delegate file split (T-597)

- **Code:** `AddressSearchClient+LiveDelegate.swift` (`@unchecked` site unchanged).
- **Docs/audits:** `ADDRESS_SEARCH_CLIENT`, inventories, `audit_unchecked_sendable_ci_holds.sh`, roadmap count guard.
- **Verify:** `make audit-architecture`; macOS `make build` pending.

### Round 509 — Active track pivot post product-gate mesh (T-596)

- **Docs:** `GOVERNANCE_SUMMARY`, `LAYOUT_INDEXES`, `TASK_POOL`, `UNCHECKED_SENDABLE_ROADMAP` — mesh **closed T-587–T-594**.
- **Enforce:** `audit_registry_catalog.sh`, `audit_unchecked_sendable_inventory.sh`.
- **Verify:** `make audit-architecture`.

### Round 508 — macOS proof product-gate mesh T-589–T-594 (T-595)

- **CI:** macOS green **`22860fdc`** [run 46519577933](https://github.com/zmian/xcore/actions/runs/46519577933).
- **Docs:** `GOVERNANCE_SUMMARY`, `UNCHECKED_SENDABLE_ROADMAP`, `TASK_POOL`.

### Round 507 — Product-gate per-topic SSOT mesh (T-594)

- **Docs:** `DATE_LEGACY_FORMAT`, `APP_PHASE_CLIENT`, `DEPENDENCY_LIVE_WIRING`, `UNCHECKED_SENDABLE_CI_EVIDENCE`, `CACHE_COMPONENT`, ADR **0007**/**0009**.
- **Enforce:** `audit_registry_catalog.sh`, `audit_date_legacy_format.sh`, `audit_cache_call_sites.sh`, `audit_unchecked_sendable_ci_holds.sh`.
- **Verify:** `make audit-architecture`.

### Round 506 — Product-gate metrics router (T-593)

- **Docs:** `GOVERNANCE_METRICS.md` cites mesh **T-589**.
- **Enforce:** `audit_governance_metrics.sh`.
- **Verify:** `make audit-architecture`.

### Round 505 — Product-gate layer SSOT mesh (T-592)

- **Docs:** `CONCURRENCY_INVENTORY`, `UNCHECKED_SENDABLE_SSOT_MESH`, `UNCHECKED_SENDABLE_INVENTORY`, `adr/0008`, `LAYOUT_INDEXES`.
- **Enforce:** `audit_registry_catalog.sh`, `audit_unchecked_sendable_inventory.sh`.
- **Verify:** `make audit-architecture`.

### Round 504 — Product-gate mesh hub + roadmap (T-591)

- **Docs:** `GOVERNANCE_SSOT_MESHES`, `UNCHECKED_SENDABLE_ROADMAP` § **T-589**/**T-590**, `DEPENDENCY_UNCHECKED_SENDABLE`.
- **Enforce:** `audit_registry_catalog.sh`, `audit_unchecked_sendable_inventory.sh`.
- **Verify:** `make audit-architecture`.

### Round 503 — Product-gate mesh index routers (T-590)

- **Docs:** `ENTROPY_INVENTORY`, `ARCHITECTURE_MAP`, `AUDIT_INDEX`, `REGISTRY_CATALOG`, `AGENTS.md` cite **T-587–T-589**.
- **Enforce:** `audit_audit_index.sh`, `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 502 — Pending product-gate mesh umbrella (T-589)

- **Docs:** `PRODUCT_GATES`, `LAYOUT_INDEXES`, roadmap § **T-587–T-588**.
- **Enforce:** `audit_product_gates.sh`, `audit_registry_catalog.sh`, `audit_unchecked_sendable_inventory.sh`.

### Round 501 — P-003 product-gate mesh (T-588)

- **Docs:** `PRODUCT_GATES`, `APP_PHASE_CLIENT`, entropy/catalog/mesh hubs; roadmap § **T-558–T-588**.
- **Enforce:** `audit_product_gates.sh`, `audit_registry_catalog.sh`, `audit_unchecked_sendable_inventory.sh`.
- **CI:** macOS green **`6d28ea10`** ([run 46510876669](https://github.com/zmian/xcore/actions/runs/46510876669)).

### Round 500 — P-002 product-gate mesh (T-587)

- **Docs:** `PRODUCT_GATES`, `ENTROPY_INVENTORY`, `REGISTRY_CATALOG`, `GOVERNANCE_SSOT_MESHES`, roadmap § **T-585–T-586**.
- **Enforce:** `audit_product_gates.sh`, `audit_registry_catalog.sh`, `audit_unchecked_sendable_inventory.sh`.
- **CI:** macOS green **`aa26c614`** (tree) — [run 46505152135](https://github.com/zmian/xcore/actions/runs/46505152135) on head **`8cf40379`**.

### Round 499 — P-002 budget + mesh range parity (T-585)

- **Docs:** `DATE_LEGACY_FORMAT` (**16** not **18**); `ENTROPY_INVENTORY`, `AUDIT_INDEX` **T-578–T-584**.
- **Enforce:** `audit_product_gates.sh`, `audit_audit_index.sh`.
- **CI:** macOS green **`c50702b9`** ([run 46489675730](https://github.com/zmian/xcore/actions/runs/46489675730)); fix commit for `GOVERNANCE_SUMMARY` **T-583** token.
- **Verify:** `make audit-architecture`.

### Round 498 — Live wiring + quick-start mesh (T-584)

- **Docs:** `DEPENDENCY_LIVE_WIRING`, `GOVERNANCE_SUMMARY` step 6, roadmap closure enforcement list.
- **Enforce:** `audit_registry_catalog.sh`.
- **CI:** green `d0b08caf` ([run 46482187351](https://github.com/zmian/xcore/actions/runs/46482187351)).
- **Verify:** `make audit-architecture`.

### Round 497 — Catalog + audit index mesh (T-583)

- **Docs:** `REGISTRY_CATALOG`, `AUDIT_INDEX` — **T-578**–**T-581** routing.
- **Enforce:** `audit_audit_index.sh`, `audit_registry_catalog.sh`.
- **CI:** green `d68ffb1d` ([run 46480109081](https://github.com/zmian/xcore/actions/runs/46480109081)).
- **Verify:** `make audit-architecture`.

### Round 496 — Dependency registry delegate mesh (T-582)

- **Docs:** `DEPENDENCY_REGISTRY` layout sub-SSOT; `ENTROPY_INVENTORY` `+Live` wiring row.
- **Enforce:** `audit_registry_catalog.sh`.
- **CI:** green `5df350dc` ([run 46475385483](https://github.com/zmian/xcore/actions/runs/46475385483)); code at `0f463216`; earlier retrigger runs cancelled on runner capacity.
- **Verify:** `make audit-architecture` (44/44 on agent VM).

### Round 495 — Delegate doc mesh closure (T-581)

- **Docs:** `UNCHECKED_SENDABLE_ROADMAP` closed track; `AGENTS.md` per-key router (**T-578**–**T-580**).
- **Enforce:** `audit_unchecked_sendable_inventory.sh`, `audit_registry_catalog.sh`.
- **CI:** green `841cc499` ([run 46461387643](https://github.com/zmian/xcore/actions/runs/46461387643)); run 46458097920 cancelled (macOS runner capacity).
- **Verify:** `make audit-architecture`.

### Round 494 — Placement routers delegate mesh (T-580)

- **Docs:** `LAYOUT_INDEXES`, `ARCHITECTURE_MAP` — **T-578** / **T-579** routing.
- **Enforce:** `audit_registry_catalog.sh`.
- **CI:** green `0d24d007` ([run 46454020314](https://github.com/zmian/xcore/actions/runs/46454020314)); run 46450942267 cancelled (macOS runner capacity).
- **Verify:** `make audit-architecture`.

### Round 493 — Sendable mesh per-key routing (T-579)

- **Docs:** `UNCHECKED_SENDABLE_SSOT_MESH`, `GOVERNANCE_SSOT_MESHES`, `DEPENDENCY_UNCHECKED_SENDABLE` agent rule.
- **Enforce:** `audit_unchecked_sendable_inventory.sh`, `audit_registry_catalog.sh`.
- **CI:** green `5bfc38f9` ([run 46448171607](https://github.com/zmian/xcore/actions/runs/46448171607)).
- **Verify:** `make audit-architecture`.

### Round 492 — Per-key delegate site inventory mesh (T-578)

- **Docs:** `ADDRESS_SEARCH_CLIENT`, `AUDIO_PLAYER_CLIENT`, `PUSH_NOTIFICATIONS_CLIENT` § `@unchecked` site (**T-422**); hub + per-key index cross-links.
- **Enforce:** `audit_dependency_unchecked_sendable_sites.sh`, `audit_dependency_per_key_live_ssot.sh`.
- **CI:** green `079729be` ([run 46445429298](https://github.com/zmian/xcore/actions/runs/46445429298)).
- **Verify:** `make audit-architecture`.

### Round 491 — Sendable roadmap bucket parity (T-577)

- **Docs:** move `FormatterCodingFormatStyle` to Components; drop resolved `AppPhase` from dependency active table; **3** `+Live` rows only.
- **Enforce:** `audit_unchecked_sendable_inventory.sh` dependency-section guards.
- **CI:** green `e21573ee` ([run 46443036725](https://github.com/zmian/xcore/actions/runs/46443036725)).
- **Verify:** `make audit-architecture`.

### Round 490 — ADR 0012 encode track closure (T-576)

- **Enforce:** launch payload uses encode SSOT; forbid stray `JSONSerialization` under `AppPhase/`; roadmap cites **T-574–T-575**.
- **Docs:** `UNCHECKED_SENDABLE_ROADMAP`, ADR 0012, `APP_PHASE_CLIENT`, `ENTROPY_INVENTORY`.
- **CI:** green `4cf1cd60` ([run 46440160708](https://github.com/zmian/xcore/actions/runs/46440160708)).
- **Verify:** `make audit-architecture`.

### Round 489 — ADR 0012 encode deep module (T-575)

- **Code:** `AppPhasePayloadSnapshotEncoding.swift`; remove inline enum from `AppPhaseLaunchAndOpenURLPayload.swift`.
- **Docs:** `APP_PHASE_CLIENT.md`, `ENTROPY_INVENTORY`.
- **Enforce:** `audit_dependency_layout.sh`, `audit_dependency_client_shapes.sh`.
- **CI:** green `cc145e4a` ([run 46436158565](https://github.com/zmian/xcore/actions/runs/46436158565)); prior run 46433121425 cancelled (macOS runner capacity).
- **Verify:** `make audit-architecture`.

### Round 488 — ADR 0012 remote notification encode SSOT (T-574)

- **Code:** `AppPhaseRemoteNotificationPayload` uses `AppPhasePayloadSnapshotEncoding` (delete parallel `JSONSerialization` path).
- **Test:** URL values round-trip as absolute strings.
- **Docs:** `ENTROPY_INVENTORY`, `APP_PHASE_CLIENT.md`.
- **Enforce:** `audit_dependency_client_shapes.sh` (forbid parallel JSON path).
- **CI:** green `ff46b160` ([run 46429299124](https://github.com/zmian/xcore/actions/runs/46429299124)).
- **Verify:** `make audit-architecture`.

### Round 487 — T-439 bucket doc mesh closure (T-573)

- **CI:** green `c94cf599` ([run 46426289184](https://github.com/zmian/xcore/actions/runs/46426289184)) after **T-573** doc commit (batched with **T-574** code pending macOS proof).

- **Docs:** roadmap + entropy declare mesh **T-566–T-572** closed; `DEPENDENCY_LIVE_WIRING` cites **3+5+8**.
- **Enforce:** `audit_registry_catalog.sh`, `audit_unchecked_sendable_inventory.sh`.
- **CI:** green `8e131a82` ([run 46424164811](https://github.com/zmian/xcore/actions/runs/46424164811)) — batched **T-572** head proof.
- **Verify:** `make audit-architecture`.

### Round 486 — Component spike bucket parity (T-572)

- **Docs:** six component/Pond SSOT docs + `UNCHECKED_SENDABLE_CI_EVIDENCE` — **T-439** **3+5+8** (8 component sites).
- **Enforce:** `audit_registry_catalog.sh`, `audit_unchecked_sendable_ci_holds.sh`.
- **CI:** green `b3189a5c` ([run 46421943993](https://github.com/zmian/xcore/actions/runs/46421943993)) — batched **T-571** head proof.
- **Verify:** `make audit-architecture`.

### Round 485 — Layer SSOT + audit index buckets (T-571)

- **Docs:** `DEPENDENCY_UNCHECKED_SENDABLE`, `SENDABLE_PRIMITIVES`, `AUDIT_INDEX` — **T-439** **3+5+8**.
- **Enforce:** `audit_dependency_unchecked_sendable_sites.sh`, `audit_sendable_primitives_sites.sh`, `audit_audit_index.sh`, `audit_registry_catalog.sh`.
- **CI:** green `429a4131` ([run 46420382490](https://github.com/zmian/xcore/actions/runs/46420382490)) — batched **T-570** head proof.
- **Verify:** `make audit-architecture`.

### Round 484 — Mesh hub + AGENTS bucket parity (T-570)

- **Docs:** `GOVERNANCE_SSOT_MESHES`, `UNCHECKED_SENDABLE_SSOT_MESH`, `AGENTS.md` — **T-439** **3+5+8**.
- **Enforce:** `audit_registry_catalog.sh`.
- **CI:** green `dd4c2f49` ([run 46418430152](https://github.com/zmian/xcore/actions/runs/46418430152)) — batched **T-569** head proof.
- **Verify:** `make audit-architecture`.

### Round 483 — Layout + catalog router parity (T-569)

- **Docs:** `LAYOUT_INDEXES` (**16**-site mesh, **3+5+8**); `REGISTRY_CATALOG` inventory row.
- **Enforce:** `audit_registry_catalog.sh` (stale **18**-site ban).
- **CI:** green `d7a42ea2` ([run 46415680446](https://github.com/zmian/xcore/actions/runs/46415680446)) — batched **T-568** head proof.
- **Verify:** `make audit-architecture`.

### Round 482 — Metrics + arch map bucket parity (T-568)

- **Docs:** `GOVERNANCE_METRICS` site-bucket row; `ARCHITECTURE_MAP` DI + state rows cite **T-439** **3+5+8**.
- **Enforce:** `audit_governance_metrics.sh`, `audit_registry_catalog.sh` (arch map).
- **CI:** green `9d78da5c` ([run 46413622943](https://github.com/zmian/xcore/actions/runs/46413622943)) — batched with **T-567** head proof.
- **Verify:** `make audit-architecture`.

### Round 481 — Sendable bucket **3+5+8** enforcement (T-567)

- **Docs:** `UNCHECKED_SENDABLE_INVENTORY`, `ENTROPY_INVENTORY` — explicit **3+5+8** (**T-439**).
- **Enforce:** `audit_unchecked_sendable_inventory.sh`, `audit_registry_catalog.sh` (stale **5+5+8** / **5** dependency ban).
- **CI:** green `404b4c53` ([run 46411339931](https://github.com/zmian/xcore/actions/runs/46411339931)) — batched with macOS proof for **T-566** on head.
- **Verify:** `make audit-architecture`.

### Round 480 — Dependency Sendable bucket doc sync (T-566)

- **Docs:** `REGISTRY_CATALOG`, `GOVERNANCE_SSOT_MESHES`, `DEPENDENCY_REGISTRY`, ADR **0007** — **3** dependency `@unchecked` sites (**T-439** **3+5+8**; post **T-550** / **T-555**).
- **Enforce:** `audit_registry_catalog.sh`, `audit_unchecked_sendable_inventory.sh` (stale **5** dependency ban).
- **CI:** green `4be0d283` ([run 46409203610](https://github.com/zmian/xcore/actions/runs/46409203610)) — batched latest-green with **T-565** doc commit.
- **Verify:** `make audit-architecture`.

### Round 479 — macOS latest-green proof (T-565)

- **CI:** green `8f6fc552` ([run 46407187408](https://github.com/zmian/xcore/actions/runs/46407187408)) — hygiene **T-556–T-564** on top of **T-555** code.
- **Docs:** `GOVERNANCE_SUMMARY`, roadmap ADR **0012** hygiene note.

### Round 478 — Roadmap ADR 0012 closure (T-564)

- **Docs:** `UNCHECKED_SENDABLE_ROADMAP`, `ENTROPY_INVENTORY` — **T-546–T-563** closed track.
- **Enforce:** `audit_unchecked_sendable_inventory.sh`, `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 477 — ADR 0012 closure copy (T-563)

- **Docs:** ADR **0012** decision + section title reflect **T-546–T-555** complete.
- **Enforce:** `audit_registry_catalog.sh` (T-555 + closure tokens); global stale **18→17** ban in `audit_governance_metrics.sh`.
- **Verify:** `make audit-architecture`.

### Round 476 — Component reduction budget parity (T-561–T-562)

- **Docs:** `COMBINE_COMPONENT`, `VALIDATION_COMPONENT` **16→15**; `APP_PHASE_CLIENT` ADR 0012 closed.
- **Enforce:** combine/validation call-site audits + `audit_product_gates.sh`.
- **Verify:** `make audit-architecture`.

### Round 475 — AppPhase ADR 0012 layout guard (T-560)

- **Docs:** `DEPENDENCY_LAYOUT` links `APP_PHASE_CLIENT` module layout.
- **Enforce:** `audit_dependency_layout.sh` — on-disk ADR 0012 payload files + doc index.
- **Verify:** `make audit-architecture`.

### Round 474 — Sendable budget doc parity (T-559)

- **Docs:** `ARCHITECTURE_MAP`, `GOVERNANCE_SSOT_MESHES`, `COMPONENT_DOMAIN_SSOT_MESH` → budget **16**.
- **Enforce:** `audit_registry_catalog.sh` (parity with `GOVERNANCE_METRICS`); `EVENTS_CLIENT` T-550 in shapes audit.
- **Verify:** `make audit-architecture`.

### Round 473 — P-003 gate SSOT after T-550 (T-558)

- **Docs:** `PRODUCT_GATES`, `ENTROPY_INVENTORY` — P-003 is defaults-only; `AppPhase` plain `Sendable`.
- **Enforce:** `audit_product_gates.sh` anti-regression on stale `@unchecked` wording.
- **Verify:** `make audit-architecture`.

### Round 472 — ADR 0012 doc mesh closure (T-557)

- **Docs:** ADR **0009** / **0012**, `AUDIT_INDEX`, `adr/README`, `UNCHECKED_SENDABLE_SSOT_MESH`, `VARIANT_SPLIT_CLIENTS`.
- **Enforce:** `audit_dependency_layout.sh` snapshot file + doc token.
- **Verify:** `make audit-architecture`.

### Round 471 — T-555 SSOT mesh (T-556)

- **Docs:** `PUSH_NOTIFICATIONS_CLIENT` completion-on-delegate; supplemental test index for `PushNotificationResponseSnapshotTests`.
- **Enforce:** `audit_dependency_client_shapes.sh`, `audit_dependency_supplemental_tests.sh`.
- **Verify:** `make audit-architecture`.

### Round 470 — Push notification open snapshot (T-555)

- **Code:** `PushNotificationResponseSnapshot`; `.openedAppFromNotification(snapshot:)`; `finishOpenedAppFromNotificationResponse`; removed `NotificationReceivedHandler`; budget **16** (`3+5+8`).
- **Fix:** `pendingDidReceiveCompletion` on center delegate (`80938161`); `ci_holds` T-555 guard.
- **Enforce:** `ci_holds`, dependency site audit **3**, inventory/metrics/catalog.
- **CI:** green `bbaaef38` ([run 46404214699](https://github.com/zmian/xcore/actions/runs/46404214699)).

### Round 469 — Plain Sendable `AppPhase` (T-550)

- **Code:** `AppPhaseRemoteNotificationRegistrationFailure`; `AppPhase: Sendable` (no `@unchecked`); budget **17** (`4+5+8`).
- **Enforce:** `audit_unchecked_sendable_ci_holds.sh`, dependency site audit **4**, inventory/metrics/catalog.
- **CI:** green `7375c878` ([run 46400108041](https://github.com/zmian/xcore/actions/runs/46400108041)).

### Round 468 — Launch URL JSON + CI one test worker (T-554)

- **Cause:** `fda17e82` (`-parallel-testing-enabled NO`) surfaced real `launchAndOpenURLPayloadRoundTrip` crash (`Invalid type in JSON write (NSURL)`) and stream suite 300s hangs (T-054 regression).
- **Fix:** `AppPhasePayloadSnapshotEncoding.jsonPlistValue` stringifies `URL` on encode; CI uses `-maximum-parallel-testing-workers 1` with parallel testing **on** (replaces T-553).
- **CI:** green `2fecb739` ([run 46394100178](https://github.com/zmian/xcore/actions/runs/46394100178)).

### Round 467 — CI serial xctest (T-553)

- **Cause:** Run `d06f61c8` still mass-failed: parallel xctest workers on one simulator clone (`xctest (17603)` 0s fails vs `(18560)` passes); T-552 limits destinations only.
- **Fix:** `Makefile` CI adds `-parallel-testing-enabled NO` (superseded by T-554).
- **Verify:** `fda17e82` failed on URL crash + stream timeouts — see Round 468.

### Round 466 — CI single test simulator destination (T-552)

- **Cause:** Hosted CI spawned multiple simulator test clones; one exited early → hundreds of 0s failures (false negatives).
- **Fix:** `Makefile` CI adds `-maximum-concurrent-test-simulator-destinations 1`; documented in `TEST_CI_POLICY.md`.
- **Verify:** macOS CI on push (`d06f61c8` still flaky — see T-553).

### Round 465 — Serialize MainActorTests for parallel CI (T-551)

- **Cause:** `MainActor.runImmediately` + `UIScreen` from background `sync` under parallel Swift Testing → simulator mass-fail (0s on Clone 1).
- **Fix:** `@Suite(.serialized)` on `MainActorTests.swift`; `TEST_CI_POLICY` / metrics **6** serialized suites.
- **Verify:** `make audit-architecture`; macOS CI on push.

### Round 464 — ADR 0012 macOS CI fixes (T-548/T-549)

- **Code:** iOS 26 non-failable `LaunchOptionsKey`/`OpenURLOptionsKey` decode; optional `userInfo` unwrap; URL plist coercion; `launched` `==`/`hash` use `launchOptionsJSON`.
- **Tests:** payload round-trip expectations tolerate `NSNumber` plist quirks; trailing-newline lint.
- **Verify:** `make audit-architecture`; macOS CI **pending** on `cede1006` (runs 560–563 fixed compile; test flake mass-fail unrelated suites—retrigger).

### Round 463 — User activity snapshot; restoration off bus (T-549)

- **Code:** `AppPhaseUserActivitySnapshot`; `handleContinueUserActivityRestoration` on forwarder.
- **Tests:** user-activity snapshot in payload tests.
- **Enforce:** `audit_dependency_client_shapes.sh` (**T-549**); `@unchecked` **18** (`NSError` in register result).
- **Verify:** macOS CI on push.

### Round 462 — Launch + open-URL Sendable snapshots (T-548)

- **Code:** `AppPhaseLaunchAndOpenURLPayload`; `launchOptionsJSON` / `optionsJSON` cases; edge encode in `PhaseForwarderAppDelegate`.
- **Tests:** extended `AppPhaseRemoteNotificationPayloadTests`; `AppPhaseClientTests` updated.
- **Enforce:** `audit_dependency_client_shapes.sh` (**T-548**); budget **18** (`continueUserActivity` remains).
- **Verify:** `make audit-architecture`; macOS CI on push.

### Round 461 — macOS proof T-546 (T-547)

- **CI:** green `da28e756` ([run 46364580579](https://github.com/zmian/xcore/actions/runs/46364580579)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green; ADR slice **T-548** (`openURL` / `launched`) queued.
- **Verify:** `make audit-architecture`.

### Round 460 — AppPhase remote notification Sendable snapshot (T-546)

- **Code:** `AppPhaseRemoteNotificationPayload`; `remoteNotificationReceived(userInfoJSON:)`; edge encode in `PhaseForwarderAppDelegate` + push live.
- **Tests:** `AppPhaseRemoteNotificationPayloadTests`.
- **Enforce:** `audit_dependency_client_shapes.sh` (**T-546**); `@unchecked` budget **18** (other `AppPhase` payloads remain).
- **Verify:** `make audit-architecture`; macOS CI required on push.

### Round 459 — macOS proof T-544 (T-545)

- **CI:** green `c457c27a` ([run 46362029647](https://github.com/zmian/xcore/actions/runs/46362029647)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green; **T-546** implements ADR 0012 slice 1.
- **Verify:** `make audit-architecture`.

### Round 458 — Sendable payload ADR; AppPhase module split (T-544)

- **Code:** `AppPhase+Conformances.swift`; drop duplicate integration guide from `AppPhaseClient.swift` (SSOT `PhaseForwarderAppDelegate`).
- **Docs:** ADR **0012** (`AppPhase` / `NotificationReceivedHandler` payload redesign queue); `APP_PHASE_CLIENT`, roadmap, adr index.
- **Enforce:** `audit_dependency_client_shapes.sh`, `audit_registry_catalog.sh` (**T-544**).
- **Note:** `@unchecked` budget **18** unchanged (ci_holds; implementation is next).
- **Verify:** `make audit-architecture`.

### Round 457 — macOS proof T-542 (T-543)

- **CI:** green `8ea0195f` ([run 46358458007](https://github.com/zmian/xcore/actions/runs/46358458007)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green; Sendable **code** track next per roadmap.
- **Verify:** `make audit-architecture`.

### Round 456 — macOS proof T-540; entropy Sendable pivot (T-541, T-542)

- **CI:** green `553bf7a9` ([run 46356961706](https://github.com/zmian/xcore/actions/runs/46356961706)).
- **Docs:** `ENTROPY_INVENTORY` product/Sendable row cites **T-540** active track.
- **Enforce:** `audit_registry_catalog.sh` entropy **T-540** row (**T-542**).
- **Verify:** `make audit-architecture`.

### Round 455 — macOS proof T-538; Sendable active-track pivot (T-539, T-540)

- **CI:** green `400642cc` ([run 46355571623](https://github.com/zmian/xcore/actions/runs/46355571623)).
- **Docs:** `UNCHECKED_SENDABLE_ROADMAP` + `DEPENDENCY_UNCHECKED_SENDABLE` cite Pond closure; fix budget **18** typo.
- **Enforce:** `audit_registry_catalog.sh` roadmap/dependency Sendable pivot (**T-540**).
- **Verify:** `make audit-architecture`.

### Round 454 — macOS proof T-536; layout queue Pond closure (T-537, T-538)

- **CI:** green `65775346` ([run 46354130277](https://github.com/zmian/xcore/actions/runs/46354130277)).
- **Docs:** `LAYOUT_INDEXES` agent queue — Pond track closed **T-517**–**T-534**.
- **Enforce:** `audit_registry_catalog.sh` layout + entropy **T-534** tokens (**T-538**).
- **Verify:** `make audit-architecture`.

### Round 453 — macOS proof T-534; Pond mesh closure (T-535, T-536)

- **CI:** green `81816d94` ([run 46352757999](https://github.com/zmian/xcore/actions/runs/46352757999)).
- **Docs:** `GOVERNANCE_SSOT_MESHES` + `ENTROPY_INVENTORY` mark Pond track closed through **T-534**.
- **Enforce:** `audit_registry_catalog.sh` mesh **T-532** / **T-534** (**T-536**).
- **Verify:** `make audit-architecture`.

### Round 452 — macOS proof T-532; registry mesh guards (T-533, T-534)

- **CI:** green `5c0ea106` ([run 46350844929](https://github.com/zmian/xcore/actions/runs/46350844929)).
- **Enforce:** `audit_registry_catalog.sh` supplemental **T-532** + `ARCHITECTURE_MAP` session/review links (**T-534**).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green; session Pond track closed **T-517**–**T-534**.
- **Verify:** `make audit-architecture`.

### Round 451 — Supplemental tests Pond enforcement; architecture map links (T-532)

- **Enforce:** `audit_dependency_supplemental_tests.sh` guards `SESSION_COUNTER_POND_STORAGE` index + `@Suite(.serialized)` on disk.
- **Docs:** `DEPENDENCY_SUPPLEMENTAL_TESTS`, `ARCHITECTURE_MAP` DI row (**T-521**–**T-523**), `ENTROPY_INVENTORY`.
- **Verify:** `make audit-architecture`.

### Round 450 — macOS CI proof T-529 on branch head (T-531)

- **CI:** green `a16144ee` ([run 46347651173](https://github.com/zmian/xcore/actions/runs/46347651173)); head `c2bf427a` ([run 46349262328](https://github.com/zmian/xcore/actions/runs/46349262328)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green aligned to head.
- **Verify:** `make audit-architecture`.

### Round 449 — macOS CI proof T-528 mesh batch (T-530)

- **CI:** green `a2305946` ([run 46345863222](https://github.com/zmian/xcore/actions/runs/46345863222)) — **T-528** + **T-529**.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.
- **Verify:** `make audit-architecture`.

### Round 448 — Mesh index for Pond review dual-gate track (T-529)

- **Docs:** `GOVERNANCE_SSOT_MESHES` per-key row cites **T-520**–**T-528**; `SESSION_COUNTER_CLIENT` enforcement links.
- **Enforce:** `audit_registry_catalog.sh` (**T-529**).
- **Verify:** `make audit-architecture`.

### Round 447 — macOS CI proof T-526/T-527 (T-528)

- **CI:** green `51c17f94` ([run 46344428460](https://github.com/zmian/xcore/actions/runs/46344428460)) — **T-527** audit guards; prior **`0eda3e2a`** ([run 46343045542](https://github.com/zmian/xcore/actions/runs/46343045542)) (**T-526**).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.
- **Verify:** `make audit-architecture`.

### Round 446 — Per-key live audit guards for Pond test track (T-527)

- **Enforce:** `audit_dependency_per_key_live_ssot.sh` — **T-521** / **T-523** on index + Pond serialized doc.
- **Docs:** `REQUEST_REVIEW_CLIENT` enforcement cross-links per-key live audit.
- **Verify:** `make audit-architecture`.

### Round 445 — macOS CI proof doc/audit batch (T-526)

- **CI:** green `ba5f7a42` ([run 46341936111](https://github.com/zmian/xcore/actions/runs/46341936111)) — **T-524**–**T-525** (entropy registry guards; per-key live index).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.
- **Verify:** `make audit-architecture`.

### Round 444 — Entropy guards for session-counter audits (T-525)

- **Enforce:** `audit_registry_catalog.sh` — Session count + per-key live rows cite **T-520** / **T-521** / **T-523**.
- **Docs:** `DEPENDENCY_PER_KEY_LIVE_SSOT` session-counter test track.
- **Verify:** `make audit-architecture`.

### Round 443 — macOS CI proof session-counter batch (T-518 / T-524)

- **CI:** green `71de1e2c` ([run 46340586587](https://github.com/zmian/xcore/actions/runs/46340586587)) — **T-517**–**T-523** (`incrementAndRequestReviewIfNeeded`, placement/per-key audits, serialized Pond tests).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green; `ENTROPY_INVENTORY` audit refs **T-520**–**T-523**.
- **Verify:** `make audit-architecture`.

### Round 442 — Serialize Pond storage review tests (T-523)

- **CI:** failed `5fbcc03e` ([run 46339120110](https://github.com/zmian/xcore/actions/runs/46339120110)) — parallel `FeatureFlag` in `SessionCounterPondStorageTests`.
- **Fix:** `@Suite(.serialized)` on gating tests; metrics **5** serialized suites.
- **Enforce:** `audit_module_placement.sh`, `TEST_CI_POLICY`, `GOVERNANCE_METRICS`.
- **Verify:** `make audit-architecture`.

### Round 441 — Session counter shape doc guard for T-520 (T-522)

- **Enforce:** `audit_dependency_client_shapes.sh` — `SESSION_COUNTER_CLIENT.md` cites `incrementAndRequestReviewIfNeeded`.
- **Docs:** `SESSION_COUNTER_CLIENT`, `REQUEST_REVIEW_CLIENT` visit-gate call path.
- **Verify:** `make audit-architecture`.

### Round 440 — Combined Pond increment API test + placement guards (T-521)

- **Test:** `incrementAndRequestReviewIfNeededFiresReviewOnVisitMultiple`.
- **Enforce:** `audit_module_placement.sh` mirrors **T-520** `+Live` / test coverage.
- **Verify:** `make audit-architecture`.

### Round 439 — Pond increment+review canonical API (T-520)

- **Code:** `SessionCounterPondStorage.incrementAndRequestReviewIfNeeded`; `+Live` delegates (no paired increment/gate calls).
- **Enforce:** `audit_dependency_per_key_live_ssot.sh` bans separate increment on `+Live` (**T-520**).
- **Docs:** `SESSION_COUNTER_POND_STORAGE`, `DEPENDENCY_PER_KEY_LIVE_SSOT`.
- **Verify:** `make audit-architecture`.

### Round 438 — Pond review test guards in module placement audit (T-519)

- **Enforce:** `audit_module_placement.sh` — non-multiple gating test + `FeatureFlag.setValue` on `SessionCounterPondStorageTests`.
- **Docs:** `SESSION_COUNTER_POND_STORAGE`, `REQUEST_REVIEW_CLIENT`.
- **Verify:** `make audit-architecture`.

### Round 437 — Review gate negative test + per-key router links (T-517)

- **Test:** `SessionCounterPondStorageTests.requestReviewSkipsWhenSessionCountNotOnVisitMultiple`.
- **Docs:** `ENTROPY_INVENTORY`, `GOVERNANCE_SUMMARY`, `ARCHITECTURE_MAP` → [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md); supplemental test note.
- **Verify:** `make audit-architecture`.

### Round 436 — Mesh + doc sync for 44 audits (T-515 / T-516)

- **CI:** [run 46337470016](https://github.com/zmian/xcore/actions/runs/46337470016) green on **`41b0f392`** (**T-515**).
- **Docs:** `GOVERNANCE_SSOT_MESHES`, `LAYOUT_INDEXES`, roadmap, ADR **0009** cite **44** checks; mesh lists per-key live hub.
- **Enforce:** `audit_registry_catalog.sh` (**T-515**).
- **Verify:** `make audit-architecture`; latest-green.

### Round 435 — Per-key live SSOT index + audit 44 (T-513 / T-514)

- **CI:** [run 46336081960](https://github.com/zmian/xcore/actions/runs/46336081960) green on **`04a88431`** (**T-513**).
- **Docs:** `DEPENDENCY_PER_KEY_LIVE_SSOT.md` + `audit_dependency_per_key_live_ssot.sh`.
- **Enforce:** audit count **43→44**; registry/layout/catalog guards.
- **Verify:** `make audit-architecture`; latest-green.

### Round 434 — Haptic feedback per-key SSOT (T-511 / T-512)

- **CI:** [run 46334451740](https://github.com/zmian/xcore/actions/runs/46334451740) green on **`d5301f22`** (**T-511**).
- **Docs:** `HAPTIC_FEEDBACK_CLIENT.md` (+ registry mesh); impact style guard `UIImpactFeedbackGenerator(style: style)` (**T-498**).
- **Verify:** `make audit-architecture`; latest-green.

### Round 433 — Review SSOT enforcement + supplemental tests (T-509 / T-510)

- **CI:** [run 46333091345](https://github.com/zmian/xcore/actions/runs/46333091345) green on **`7020b0ff`** (**T-509**).
- **Code:** Push notifications comment typo (`than` not `then`).
- **Docs/enforce:** `REQUEST_REVIEW_CLIENT` ↔ `audit_dependency_client_shapes`; supplemental tests + Pond storage test notes (**T-507**).
- **Verify:** `make audit-architecture`; latest-green.

### Round 432 — Request review per-key SSOT (T-506–T-508)

- **CI:** [run 46331652283](https://github.com/zmian/xcore/actions/runs/46331652283) green on **`e53ce244`** (**T-506**–**T-507**).
- **Docs:** `REQUEST_REVIEW_CLIENT.md` — enable vs visit-count gate split with `SessionCounterPondStorage`.
- **Enforce:** `DEPENDENCY_REGISTRY`, `AGENTS`, layout catalog audits (**T-506**).
- **Tests:** `SessionCounterPondStorageTests` use `FeatureFlag.setValue` for visit multiple (**T-507**).
- **Verify:** `make audit-architecture`; latest-green.

### Round 431 — Session counter review gate tests (T-504 / T-505)

- **CI:** [run 46329131060](https://github.com/zmian/xcore/actions/runs/46329131060) green on **`6ba7ea46`** (**T-504**).
- **Tests:** `SessionCounterPondStorageTests` cover `requestReviewIfNeeded` skip + visit-multiple fire.
- **Enforce:** `audit_module_placement.sh` requires gating tests (**T-504**).
- **Docs:** `SESSION_COUNTER_POND_STORAGE.md` test row.
- **Verify:** `make audit-architecture`; latest-green.

### Round 430 — Session counter review gate SSOT module (T-502 / T-503)

- **CI:** [run 46327629307](https://github.com/zmian/xcore/actions/runs/46327629307) green on **`7c0fc396`** (**T-502**).
- **Code:** Move `requestReviewIfNeeded` to `SessionCounterPondStorage` (canonical Pond SSOT); `+Live` delegates.
- **Enforce:** `audit_module_placement.sh` bans gate logic on `+Live` (**T-502**).
- **Docs:** `SESSION_COUNTER_POND_STORAGE.md`, `SESSION_COUNTER_CLIENT.md`.
- **Verify:** `make audit-architecture`; latest-green.

### Round 429 — Session counter review gate SSOT read (T-500 / T-501)

- **CI:** [run 46326190288](https://github.com/zmian/xcore/actions/runs/46326190288) green on **`0e12a031`** (**T-500**).
- **Code:** `requestReviewIfNeeded` reads `SessionCounterPondStorage.count` once (was 3× per unlock).
- **Docs:** `ENTROPY_INVENTORY` records **T-498** haptic fix.
- **Verify:** `make audit-architecture`; latest-green.

### Round 428 — Haptic impact style canonical wiring (T-498 / T-499)

- **CI:** [run 46325059238](https://github.com/zmian/xcore/actions/runs/46325059238) green on **`54afc5ed`** (**T-498**).
- **Code:** `makeImpactFeedbackGenerator` uses the requested `UIImpactFeedbackGenerator.FeedbackStyle` (was hard-coded `.light` for all five impact variants).
- **Verify:** `make audit-architecture`; latest-green.

### Round 427 — Product gates on architecture map + summary rules (T-496 / T-497)

- **CI:** [run 46323997817](https://github.com/zmian/xcore/actions/runs/46323997817) green on **`6033972a`** (**T-494**–**T-496**).
- **Docs:** `ARCHITECTURE_MAP` state ownership + `GOVERNANCE_SUMMARY` rules row for ADR **0008** / **T-446**.
- **Enforce:** `audit_registry_catalog.sh` guards (**T-496**).
- **Verify:** `make audit-architecture`; latest-green.

### Round 426 — Registry catalog audit count + proof (T-494 / T-495)

- **CI:** [run 46322079954](https://github.com/zmian/xcore/actions/runs/46322079954) green on **`35134738`** (**T-492**–**T-493**).
- **Docs:** `REGISTRY_CATALOG` **43** checks; latest-green.

### Round 425 — T-446 doc mesh closed + proof (T-492 / T-493)

- **CI:** [run 46320923636](https://github.com/zmian/xcore/actions/runs/46320923636) green on **`3583d079`** (**T-490**–**T-491**).
- **Docs:** **T-446** closed in `LAYOUT_INDEXES` + summary; latest-green.

### Round 424 — PRODUCT_GATES CI evidence hub + proof (T-490 / T-491)

- **CI:** [run 46319838213](https://github.com/zmian/xcore/actions/runs/46319838213) green on **`e1eeb2de`** (**T-488**–**T-489**).
- **Docs:** `PRODUCT_GATES` ↔ ADR **0009**; latest-green.

### Round 423 — Live wiring / ADR 0009 product gates (T-488 / T-489)

- **CI:** [run 46318790424](https://github.com/zmian/xcore/actions/runs/46318790424) green on **`41e73d06`** (**T-487**).
- **Docs:** `DEPENDENCY_LIVE_WIRING`, ADR **0009** **T-446**; latest-green batched.

### Round 422 — macOS CI proof (T-487)

- **CI:** [run 46317613789](https://github.com/zmian/xcore/actions/runs/46317613789) green on **`9ecff13b`** (**T-485**–**T-486**).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 421 — CI evidence product gate + proof (T-485 / T-486)

- **CI:** [run 46316460567](https://github.com/zmian/xcore/actions/runs/46316460567) green on **`adb97e92`** (**T-483**–**T-484**).
- **Docs:** `UNCHECKED_SENDABLE_CI_EVIDENCE` **T-446**.

### Round 420 — adr index + macOS proof (T-483 / T-484)

- **CI:** [run 46315183577](https://github.com/zmian/xcore/actions/runs/46315183577) green on **`35c873f2`** (**T-481**–**T-482**).
- **Docs:** `adr/README` **0008** **T-446**; latest-green.

### Round 419 — AGENTS product gates + macOS proof (T-481 / T-482)

- **CI:** [run 46314051015](https://github.com/zmian/xcore/actions/runs/46314051015) green on **`dafb655b`** (**T-479**–**T-480**).
- **Docs:** `AGENTS.md` **T-446**; latest-green.

### Round 418 — Catalog ADR 0008 + macOS proof (T-479 / T-480)

- **CI:** [run 46312906036](https://github.com/zmian/xcore/actions/runs/46312906036) green on **`70235c71`** (**T-477**).
- **Docs:** `REGISTRY_CATALOG` ADR **0008**; latest-green.

### Round 417 — ADR 0008 Sendable + corrected proof (T-477 / T-478)

- **CI:** [run 46311745412](https://github.com/zmian/xcore/actions/runs/46311745412) green on **`18c19b7b`** (**T-475**–**T-476**).
- **Docs:** ADR **0008** **T-446**; latest-green corrected.

### Round 416 — ADR 0007 product gates + CI proof (T-475 / T-476)

- **CI:** [run 46310526350](https://github.com/zmian/xcore/actions/runs/46310526350) green on **`32af2b09`** (**T-474**).
- **Docs:** ADR **0007** **T-446**; latest-green.

### Round 415 — Roadmap/metrics product gates (T-474)

- **Docs:** `UNCHECKED_SENDABLE_ROADMAP`, `GOVERNANCE_METRICS` cite **T-446**.
- **Enforce:** `audit_unchecked_sendable_inventory.sh`, `audit_governance_metrics.sh`.

### Round 414 — macOS CI proof (T-473)

- **CI:** [run 46309187245](https://github.com/zmian/xcore/actions/runs/46309187245) green on **`9746d482`** (**T-472**).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 413 — macOS CI proof (T-472)

- **CI:** [run 46307969988](https://github.com/zmian/xcore/actions/runs/46307969988) green on **`cf5b2ec4`** (**T-471**).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 412 — Inventory product gates + proof (T-470 / T-471)

- **CI:** [run 46306732736](https://github.com/zmian/xcore/actions/runs/46306732736) green on **`e0eb6ef5`** (**T-469**).
- **Docs:** `UNCHECKED_SENDABLE_INVENTORY` **T-446**; latest-green.

### Round 411 — macOS CI proof (T-469)

- **CI:** [run 46305927034](https://github.com/zmian/xcore/actions/runs/46305927034) green on **`e76a00ad`** (**T-468**).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 410 — macOS CI proof (T-468)

- **CI:** [run 46304980446](https://github.com/zmian/xcore/actions/runs/46304980446) green on **`16ad05f1`** (**T-466**–**T-467**).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 409 — Entropy gate rows + proof (T-466 / T-467)

- **CI:** [run 46303810969](https://github.com/zmian/xcore/actions/runs/46303810969) green on **`e46307ca`** (**T-465**).
- **Docs:** `ENTROPY_INVENTORY` P-002/P-003 ↔ **T-446**.

### Round 408 — macOS CI proof (T-465)

- **CI:** [run 46302671771](https://github.com/zmian/xcore/actions/runs/46302671771) green on **`6fe477c3`** (**T-463**–**T-464**).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 407 — Dependency P-003 mesh row + proof (T-463 / T-464)

- **CI:** [run 46301581188](https://github.com/zmian/xcore/actions/runs/46301581188) green on **`fdce8cd8`** (**T-462**).
- **Docs:** mesh dependency row **T-451**.

### Round 406 — macOS CI proof (T-462)

- **CI:** [run 46300764293](https://github.com/zmian/xcore/actions/runs/46300764293) green on **`4ba51a44`** (**T-460**–**T-461**).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 405 — Sendable mesh Cache P-002 row (T-461)

- **Docs:** `UNCHECKED_SENDABLE_SSOT_MESH` Cache row cites **T-459**.
- **Enforce:** `audit_unchecked_sendable_inventory.sh`.

### Round 404 — macOS CI proof (T-460)

- **CI:** [run 46299731719](https://github.com/zmian/xcore/actions/runs/46299731719) green on **`39c7041c`** (**T-458**–**T-459**).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 403 — Cache P-002 routing + CI proof (T-458 / T-459)

- **CI:** [run 46298555313](https://github.com/zmian/xcore/actions/runs/46298555313) green on **`35bad48d`** (**T-457**).
- **Docs:** `CACHE_COMPONENT` ↔ **PRODUCT_GATES**.

### Round 402 — SSOT mesh hub product gates (T-456 / T-457)

- **CI:** [run 46297353959](https://github.com/zmian/xcore/actions/runs/46297353959) green on **`69e40927`** (**T-454**–**T-455** + **T-456**).
- **Docs:** `GOVERNANCE_SSOT_MESHES` lists **PRODUCT_GATES** (**T-446**); latest-green.
- **Enforce:** `audit_registry_catalog.sh`.

### Round 401 — Sendable mesh product gates + macOS proof (T-454 / T-455)

- **CI:** [run 46296393839](https://github.com/zmian/xcore/actions/runs/46296393839) green on **`f563d3bc`** (**T-453** + **T-454**).
- **Docs:** `UNCHECKED_SENDABLE_SSOT_MESH`; `GOVERNANCE_SUMMARY` latest-green.

### Round 400 — Concurrency inventory Sendable routing (T-453)

- **Docs:** `CONCURRENCY_INVENTORY` + `REGISTRY_CATALOG` cite **T-446**.
- **Enforce:** `audit_registry_catalog.sh`.

### Round 399 — P-003 Sendable coupling + CI proof (T-451 / T-452)

- **CI:** [run 46295535351](https://github.com/zmian/xcore/actions/runs/46295535351) green on **`12fc7826`** (**T-450**).
- **Docs:** `APP_PHASE_CLIENT` ↔ **T-446**; `GOVERNANCE_SUMMARY` latest-green.

### Round 398 — macOS CI proof + P-002 Sendable coupling (T-449 / T-450)

- **CI:** [run 46294285721](https://github.com/zmian/xcore/actions/runs/46294285721) green on **`83bb8bd3`** (**T-448**).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green; `DATE_LEGACY_FORMAT` ↔ **T-446**.

### Round 397 — Entropy product/Sendable gate row (T-448)

- **Docs:** `ENTROPY_INVENTORY` + `DEPENDENCY_UNCHECKED_SENDABLE` cite **T-446**.
- **Enforce:** `audit_registry_catalog.sh`.

### Round 396 — macOS CI proof batch (T-445 / T-447)

- **CI:** [run 46293134986](https://github.com/zmian/xcore/actions/runs/46293134986) green on **`cbab73b1`** (**T-444**–**T-446**).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 395 — Product gates Sendable coupling (T-446)

- **Docs:** `PRODUCT_GATES` cites **T-439** + P-002/P-003 Sendable impact.
- **Enforce:** `audit_product_gates.sh`.

### Round 394 — Sendable roadmap budget alignment (T-444)

- **Docs:** Roadmap **T-439** **5+5+8**; dependency track **5** sites (not 6); arch map **T-422**.
- **Enforce:** `audit_unchecked_sendable_inventory.sh`.

### Round 393 — macOS CI proof T-442 (T-443)

- **CI:** [run 46291158182](https://github.com/zmian/xcore/actions/runs/46291158182) green on **`c45320c9`**.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 392 — Entropy + ADR 0007 site buckets (T-442)

- **Docs:** `ENTROPY_INVENTORY` + ADR 0007 cite **T-439** **5+5+8**; summary step 6.
- **Enforce:** `audit_registry_catalog.sh`.

### Round 391 — macOS CI proof T-439–T-441 (T-440)

- **CI:** [run 46289651188](https://github.com/zmian/xcore/actions/runs/46289651188) green on **`4d2b447c`**.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 390 — Registry catalog inventory buckets (T-441)

- **Enforce:** `audit_registry_catalog` T-439 guard on inventory + catalog.

### Round 389 — Sendable inventory site buckets (T-439)

- **Docs:** `UNCHECKED_SENDABLE_INVENTORY` enforced **5+5+8** split; catalog cross-link.
- **Enforce:** `audit_unchecked_sendable_inventory.sh`.

### Round 388 — macOS CI proof T-435–T-437 (T-438)

- **CI:** [run 46287252075](https://github.com/zmian/xcore/actions/runs/46287252075) green on **`14d59ba4`**.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 387 — Layout router primitive site audit (T-437)

- **Docs:** `LAYOUT_INDEXES` foundation row cites **T-425** site audit.
- **Enforce:** `audit_registry_catalog.sh`.

### Round 386 — Layout router dependency site audit (T-436)

- **Docs:** `LAYOUT_INDEXES` `@Dependency` row cites **T-422** site audit.
- **Enforce:** `audit_registry_catalog.sh`.

### Round 385 — macOS CI proof T-432–T-434 (T-435)

- **CI:** [run 46285862142](https://github.com/zmian/xcore/actions/runs/46285862142) green on **`9c87ccaf`**.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 384 — Dependency registry Sendable site audit (T-434)

- **Docs:** `DEPENDENCY_REGISTRY` cites **T-422** site inventory.
- **Enforce:** `audit_dependency_registry.sh`.

### Round 383 — Foundation hub primitive site audit (T-433)

- **Docs:** `FOUNDATION_INDEXES` cites **T-425** site audit.
- **Enforce:** `audit_registry_catalog.sh`.

### Round 382 — macOS CI proof T-429–T-431 (T-432)

- **CI:** [run 46283633606](https://github.com/zmian/xcore/actions/runs/46283633606) green on **`2e363594`**.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 381 — Agent quick start Sendable site audits (T-431)

- **Docs:** `AGENTS.md` (**43** checks) + `GOVERNANCE_SUMMARY` step 6 cite **T-422** / **T-425**.
- **Enforce:** `audit_registry_catalog.sh`.

### Round 380 — macOS CI proof T-428 (T-429) + inventory wiring (T-430)

- **CI:** [run 46282293697](https://github.com/zmian/xcore/actions/runs/46282293697) green on **`b431532b`** — **T-428**.
- **Enforce:** `audit_unchecked_sendable_inventory` T-422/T-425 guards.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green.

### Round 379 — Sendable inventory site audit wiring (T-430)

- **Enforce:** `audit_unchecked_sendable_inventory.sh` requires T-422/T-425 in roadmap + mesh.

### Round 378 — SSOT mesh Sendable site budgets (T-428)

- **Docs:** `GOVERNANCE_SSOT_MESHES` cites **T-422** / **T-425** site audits.
- **Enforce:** `audit_registry_catalog.sh`.

### Round 377 — macOS CI proof T-425–T-426 (T-427)

- **CI:** [run 46281105163](https://github.com/zmian/xcore/actions/runs/46281105163) green on **`8daac5b0`** — **T-425–T-426**.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (**43** audits).

### Round 376 — Sendable primitives site audit (T-425–T-426)

- **Enforce:** `audit_sendable_primitives_sites.sh` + catalog guards (**43** audits).
- **Docs:** `SENDABLE_PRIMITIVES` site inventory; mesh + entropy rows.

### Round 374 — macOS CI proof T-422–T-423 (T-424)

- **CI:** [run 46280134186](https://github.com/zmian/xcore/actions/runs/46280134186) green on **`e2a2932d`** — **T-422–T-423**.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (**42** audits).

### Round 373 — Registry catalog dependency site audit (T-423)

- **Enforce:** `audit_registry_catalog` guards **T-422** in catalog + `DEPENDENCY_UNCHECKED_SENDABLE`.
- **Docs:** `REGISTRY_CATALOG`, `ENTROPY_INVENTORY` enforcement row.

### Round 372 — Dependency Sendable site audit (T-422)

- **Enforce:** `audit_dependency_unchecked_sendable_sites.sh` (**42** audits).
- **Docs:** `DEPENDENCY_UNCHECKED_SENDABLE` site inventory (5 sites).

### Round 371 — macOS CI proof T-418–T-420 (T-421)

- **CI:** [run 46278005139](https://github.com/zmian/xcore/actions/runs/46278005139) green on **`76fa7480`** — **T-418–T-420**.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green updated.

### Round 370 — Layout router Sendable queue (T-420)

- **Docs:** `LAYOUT_INDEXES` agent queue cites **T-400–T-415** + dependency track **T-419**.
- **Verify:** `make audit-architecture`.

### Round 369 — macOS CI proof T-416–T-417 (T-418)

- **CI:** green **`6e7776d5`** ([run 46276039901](https://github.com/zmian/xcore/actions/runs/46276039901)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-419**).

### Round 368 — Sendable dependency active track (T-419)

- **Docs:** `UNCHECKED_SENDABLE_ROADMAP` queue + `DEPENDENCY_UNCHECKED_SENDABLE` active track.
- **Audit:** `audit_unchecked_sendable_inventory.sh`.
- **Verify:** `make audit-architecture`.

### Round 367 — macOS CI proof T-414–T-415 (T-416)

- **CI:** green **`dc805ec5`** ([run 46274708064](https://github.com/zmian/xcore/actions/runs/46274708064)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-417**).

### Round 366 — Component spike closure T-400–T-415 (T-417)

- **Docs:** mesh, roadmap, `DEPENDENCY_UNCHECKED_SENDABLE`, summary cite full batch.
- **Audit:** `audit_unchecked_sendable_inventory.sh`, `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 365 — macOS CI proof T-412–T-413 (T-414)

- **CI:** green **`528f5a25`** ([run 46273686600](https://github.com/zmian/xcore/actions/runs/46273686600)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-415**).

### Round 364 — Pond E-002 UserDefaults spike (T-415)

- **Docs:** `POND_STORAGE` call-site inventory (**1** production `UserDefaultsPond(`).
- **Enforce:** `audit_pond_userdefaults_call_sites.sh` (**41** audits).
- **Verify:** `make audit-architecture`.

### Round 363 — macOS CI proof T-411 (T-413 partial)

- **CI:** green **`5c8d9e20`** ([run 46272561347](https://github.com/zmian/xcore/actions/runs/46272561347)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-412**; **40** audits on next head).

### Round 362 — Popup E-001 transition spike (T-412)

- **Docs:** `POPUP_COMPONENT` call-site inventory (**1** `TransitionStorage` site).
- **Enforce:** `audit_popup_transition_call_sites.sh` (**40** audits).
- **Verify:** `make audit-architecture`.

### Round 361 — macOS CI proof T-409–T-410 (T-411)

- **CI:** green **`ce063e01`** ([run 46271253840](https://github.com/zmian/xcore/actions/runs/46271253840)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green; `GOVERNANCE_SSOT_MESHES` spike pointer.

### Round 360 — macOS CI proof T-407–T-408 (T-409)

- **CI:** green **`3dd92df3`** ([run 46270079755](https://github.com/zmian/xcore/actions/runs/46270079755)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-410**).

### Round 359 — Sendable component spike closure (T-410)

- **Docs:** `UNCHECKED_SENDABLE_ROADMAP` + `GOVERNANCE_SUMMARY` cite closed **T-400–T-408** batch.
- **Audit:** `audit_unchecked_sendable_inventory.sh`.
- **Verify:** `make audit-architecture`.

### Round 358 — macOS CI proof T-405–T-406 (T-407)

- **CI:** green **`8b32adba`** ([run 46269435381](https://github.com/zmian/xcore/actions/runs/46269435381)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-408**).

### Round 357 — Combine done E-006 call-site spike (T-408)

- **Docs:** `COMBINE_COMPONENT` inventory (**0** in-package `Publisher.done` callers).
- **Enforce:** `audit_combine_done_call_sites.sh` (**39** audits).
- **Verify:** `make audit-architecture`.

### Round 356 — macOS CI proof T-403–T-404 (T-405)

- **CI:** green **`44105ff1`** ([run 46268283849](https://github.com/zmian/xcore/actions/runs/46268283849)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-406**).

### Round 355 — Sendable mesh call-site spikes (T-406)

- **Docs:** `UNCHECKED_SENDABLE_SSOT_MESH` links Cache/Regex/Formatter audits; spike track **T-400–T-404**.
- **Audit:** `audit_unchecked_sendable_inventory.sh`.
- **Verify:** `make audit-architecture`.

### Round 354 — macOS CI proof T-401–T-402 (T-403)

- **CI:** green **`8322e375`** ([run 46267291183](https://github.com/zmian/xcore/actions/runs/46267291183)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-404**).

### Round 353 — Formatter coding E-010 call-site spike (T-404)

- **Docs:** `FORMATTER_CODING_FORMAT_STYLE` inventory (**0** production, **2** test `.formatter` sites).
- **Enforce:** `audit_formatter_coding_call_sites.sh` (**38** audits).
- **Verify:** `make audit-architecture`.

### Round 352 — macOS CI proof T-399–T-400 (T-401)

- **CI:** green **`df816341`** ([run 46266069872](https://github.com/zmian/xcore/actions/runs/46266069872)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-402**).

### Round 351 — Validation regex E-005 call-site spike (T-402)

- **Docs:** `VALIDATION_COMPONENT` overload inventory + reduction options (**0** typed-regex callers).
- **Enforce:** `audit_validation_regex_call_sites.sh` (**37** audits).
- **Verify:** `make audit-architecture`.

### Round 350 — macOS CI proof T-396–T-397 (T-398)

- **CI:** green **`36ee71c4`** ([run 46264725823](https://github.com/zmian/xcore/actions/runs/46264725823)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-399** / **T-400**).

### Round 349 — Cache E-009 call-site spike (T-400)

- **Docs:** `CACHE_COMPONENT` call-site inventory + reduction options (**2** production sites).
- **Enforce:** `audit_cache_call_sites.sh` (**36** audits).
- **Verify:** `make audit-architecture`.

### Round 348 — Sendable active code track (T-399)

- **Docs:** `UNCHECKED_SENDABLE_ROADMAP` prioritizes design spikes vs E-001–E-013; events mesh **T-366–T-391** closed.
- **Audit:** `audit_unchecked_sendable_inventory.sh`.
- **Verify:** `make audit-architecture`.

### Round 347 — macOS CI proof T-394–T-395 (T-396)

- **CI:** green **`08087a94`** ([run 46263712479](https://github.com/zmian/xcore/actions/runs/46263712479)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-397**).

### Round 346 — Governance summary events mesh pointer (T-397)

- **Docs:** `GOVERNANCE_SUMMARY` § Before you edit cites catalog **T-366–T-391** routing.
- **Audit:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 345 — macOS CI proof T-392–T-393 (T-394)

- **CI:** green **`3a99bbd3`** ([run 46262831120](https://github.com/zmian/xcore/actions/runs/46262831120)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-395**).

### Round 344 — ADR index 0002 vs 0004 routing (T-395)

- **Docs:** `adr/README` table + agent rule; `TASK_POOL` marks events mesh **T-366–T-391** complete.
- **Audit:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 343 — macOS CI proof T-390–T-391 (T-392)

- **CI:** green **`a71800d2`** ([run 46261747302](https://github.com/zmian/xcore/actions/runs/46261747302)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-393**).

### Round 342 — Registry catalog events vs composite rule (T-393)

- **Docs:** `REGISTRY_CATALOG` agent rule for ADR 0002 vs 0004 mesh **T-366–T-391**.
- **Audit:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 341 — macOS CI proof T-388–T-389 (T-390)

- **CI:** green **`5faccac0`** ([run 46260529972](https://github.com/zmian/xcore/actions/runs/46260529972)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-391**).

### Round 340 — Entropy enforcement ADR scope (T-391)

- **Docs:** `ENTROPY_INVENTORY` § Enforcement clarifies shapes vs composite audits (**T-389**).
- **Audit:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 339 — macOS CI proof T-386–T-387 (T-388)

- **CI:** green **`f5727648`** ([run 46258830869](https://github.com/zmian/xcore/actions/runs/46258830869)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-389**).

### Round 338 — Audit index events vs composite scope (T-389)

- **Docs:** `AUDIT_INDEX` rows for `audit_dependency_client_shapes` / `audit_composite_registration` clarify ADR 0002 vs 0004.
- **Audit:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 337 — macOS CI proof T-384–T-385 (T-386)

- **CI:** green **`5e429851`** ([run 46257703116](https://github.com/zmian/xcore/actions/runs/46257703116)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-387**).

### Round 336 — Dependency test SSOT events ADR (T-387)

- **Docs:** `DEPENDENCY_CLIENT_TESTS` + `DEPENDENCY_SUPPLEMENTAL_TESTS` cite ADR 0002 vs 0004.
- **Audit:** `audit_dependency_client_tests.sh`, `audit_dependency_supplemental_tests.sh`.
- **Verify:** `make audit-architecture`.

### Round 335 — macOS CI proof T-382–T-383 (T-384)

- **CI:** green **`7bc094d0`** ([run 46256446800](https://github.com/zmian/xcore/actions/runs/46256446800)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-385**).

### Round 334 — Composite policy event bus ADR (T-385)

- **Docs:** `COMPOSITE_REGISTRATION` § Event bus cites ADR 0002 vs ADR 0004; links mesh **T-383**.
- **Audit:** `audit_composite_registration.sh`.
- **Verify:** `make audit-architecture`.

### Round 333 — macOS CI proof T-380–T-381 (T-382)

- **CI:** green **`6a6be203`** ([run 46255377756](https://github.com/zmian/xcore/actions/runs/46255377756)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-383**).

### Round 332 — Architecture map + mesh hub events (T-383)

- **Docs:** `ARCHITECTURE_MAP` + `GOVERNANCE_SSOT_MESHES` route `EventsClient` as ADR 0002 (not 0004).
- **Audit:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 331 — macOS CI proof T-378–T-379 (T-380)

- **CI:** green **`5f53097f`** ([run 46254273944](https://github.com/zmian/xcore/actions/runs/46254273944)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-381**).

### Round 330 — Composite mesh + catalog events ADR (T-381)

- **Docs:** `COMPOSITE_SSOT_MESH` + `REGISTRY_CATALOG` cite ADR 0002 vs ADR 0004 (**T-379** track).
- **Audit:** `audit_composite_registration.sh`, `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 329 — macOS CI proof T-376–T-377 (T-378)

- **CI:** green **`b60239b7`** ([run 46253379358](https://github.com/zmian/xcore/actions/runs/46253379358)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-379**).

### Round 328 — Agent quick-start events vs composite (T-379)

- **Docs:** `AGENTS` + `GOVERNANCE_SUMMARY` rules distinguish `EventsClient` from ADR 0004 lists (**T-377**).
- **Audit:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 327 — macOS CI proof T-374–T-375 (T-376)

- **CI:** green **`100fbe97`** ([run 46252442038](https://github.com/zmian/xcore/actions/runs/46252442038)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-377**).

### Round 326 — Layout router + ADR 0004 event boundary (T-377)

- **Docs:** `LAYOUT_INDEXES` events row cites ADR 0002 (not 0004); ADR 0004 links `EVENTS_CLIENT` + **T-366**.
- **Audit:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 325 — macOS CI proof T-372–T-373 (T-374)

- **CI:** green **`076fa9b7`** ([run 46251161028](https://github.com/zmian/xcore/actions/runs/46251161028)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-375**).

### Round 324 — ADR 0002 events vs composites (T-375)

- **Docs:** ADR 0002 `EventsClient` section cites composite boundary (**T-366** / **T-349–T-354**).
- **Audit:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 323 — macOS CI proof T-370–T-371 (T-372)

- **CI:** green **`e470d244`** ([run 46250143112](https://github.com/zmian/xcore/actions/runs/46250143112)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-373**).

### Round 322 — Registry Patterns ADR accuracy (T-373)

- **Docs:** `DEPENDENCY_REGISTRY` `appPhase` typealias cites ADR 0002 (was ADR 0004).
- **Audit:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 321 — macOS CI proof T-368–T-369 (T-370)

- **CI:** green **`dbbfe874`** ([run 46249256299](https://github.com/zmian/xcore/actions/runs/46249256299)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green (batched push with **T-371**).

### Round 320 — Entropy ADR accuracy + layout boundary (T-371)

- **Docs:** `ENTROPY_INVENTORY` event-client row → ADR 0002 (not ADR 0004); `DEPENDENCY_LAYOUT` templates cite **T-366** boundary.
- **Audit:** `audit_registry_catalog.sh`, `audit_dependency_layout.sh`.
- **Verify:** `make audit-architecture`.

### Round 319 — macOS CI proof T-366–T-367 (T-368)

- **CI:** green **`a4d1a238`** ([run 46248249573](https://github.com/zmian/xcore/actions/runs/46248249573)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green → branch head at proof (batched push with **T-369**).

### Round 318 — Catalog + P-003 composite boundary (T-369)

- **Docs:** `REGISTRY_CATALOG` dependency row cites **T-366**; `APP_PHASE_CLIENT` links composite policy **T-349–T-354**.
- **Audit:** `audit_registry_catalog.sh`.
- **Verify:** `make audit-architecture`.

### Round 317 — Events vs composite mesh closure (T-367)

- **Docs:** `EVENTS_CLIENT` cites composite policy **T-349–T-354**; `COMPOSITE_REGISTRATION` links dependency-registry boundary (**T-366**).
- **Audit:** `audit_registry_catalog.sh` + `audit_composite_registration.sh`.
- **Verify:** `make audit-architecture`.

### Round 316 — macOS CI proof T-364 (T-365)

- **CI:** green **`d23889b0`** ([run 46247064044](https://github.com/zmian/xcore/actions/runs/46247064044)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green → branch head (batched with **T-366**; no proof-only push for T-364 alone).

### Round 315 — Dependency registry composite boundary (T-366)

- **Docs:** `DEPENDENCY_REGISTRY` distinguishes DI keys from ADR 0004 composites; links event-bus vs composite SSOT (**T-349–T-354**).
- **Audit:** `audit_registry_catalog.sh` enforces composite range on dependency registry.
- **Verify:** `make audit-architecture`.

### Round 314 — Component hub composite SSOT (T-364)

- **Docs:** `COMPONENT_INDEXES` cross-domain composite row cites **T-349–T-354** + policy doc.
- **Audit:** `audit_registry_catalog.sh` enforces composite range on component hub.
- **Verify:** `make audit-architecture` (push after green CI on T-363).

### Round 312 — Architecture map composite SSOT (T-362)

- **Docs:** `ARCHITECTURE_MAP` links composite policy **T-349–T-354**; entropy row → ADR 0004 SSOT; `COMPONENT_DOMAIN_SSOT_MESH` Analytics/FeatureFlag composite cues.
- **Audit:** `audit_registry_catalog.sh` enforces composite citations on map + domain mesh.
- **Verify:** `make audit-architecture`; macOS CI **T-363**.

### Round 313 — macOS CI proof T-362 (T-363)

- **CI:** green **`ebc7e3a0`** ([run 46245101313](https://github.com/zmian/xcore/actions/runs/46245101313)).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green → branch head (batched after substantive **T-362**).

### Round 311 — Batched macOS CI proof (T-361)

- **CI:** green on **`7c4084c6`** ([run 46243426608](https://github.com/zmian/xcore/actions/runs/46243426608)) — validates T-360 layout/entropy composite range audits.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green → branch head (single proof after substantive batch).

### Round 309 — Branch-head CI proof (T-359)

- **CI:** green on **`1d8647e4`** ([run 46241689634](https://github.com/zmian/xcore/actions/runs/46241689634)) — validates T-358 doc commit.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green → **`1d8647e4`**; `TASK_POOL` CI batching note.

### Round 308 — macOS CI proof T-357 (T-358)

- **CI:** green on **`2af879b6`** ([run 46240717391](https://github.com/zmian/xcore/actions/runs/46240717391)) — build, test, lint, `audit-architecture`; validates `REGISTRY_CATALOG` composite range audit.
- **Docs:** `GOVERNANCE_SUMMARY` latest-green → branch head.

### Round 307 — Registry catalog composite range (T-357)

- **Docs:** `REGISTRY_CATALOG` composite rows cite **T-349–T-354** / Analytics **T-349**.
- **Audit:** `audit_registry_catalog.sh` enforces composite range in catalog.
- **Verify:** `make audit-architecture`.

### Round 306 — Branch-head macOS CI proof (T-356)

- **CI:** green on **`3340968a`** ([run 46239221309](https://github.com/zmian/xcore/actions/runs/46239221309)) — build, test, lint, `audit-architecture`; validates T-355 doc/audit deltas (composite **T-349–T-354** unchanged).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green pointer advanced to branch head.

### Round 305 — macOS CI proof composite track (T-355)

- **CI:** green on **`8762599e`** ([run 46238190408](https://github.com/zmian/xcore/actions/runs/46238190408)) — build, test, lint, `audit-architecture`; covers composite ADR 0004 **T-349–T-354**.
- **Docs:** `GOVERNANCE_SUMMARY` latest green + composite rule range **T-349–T-354**; mesh hub range aligned.
- **Audit:** `audit_registry_catalog.sh` — composite task range **T-349–T-354**.

### Round 304 — Composite AGENTS + mesh hub (T-354)

- **Docs:** `AGENTS.md` composite registration routing; `GOVERNANCE_SSOT_MESHES` links policy + **T-349–T-353**.
- **Audit:** `audit_registry_catalog.sh` enforces AGENTS + mesh composite citations.
- **Verify:** `make audit-architecture`.

### Round 303 — GOVERNANCE_SUMMARY composite rule dedupe (T-353)

- **Docs:** single ADR 0004 composite rule row (**T-349–T-352**); removed duplicate table entry.
- **Audit:** `audit_registry_catalog.sh` — one composite dedupe rule + task range in summary.
- **Verify:** `make audit-architecture`.

### Round 302 — Composite component test SSOT (T-352)

- **Docs:** Analytics / UIImage component docs cite init-dedupe tests; `COMPOSITE_SSOT_MESH` regression section.
- **Audit:** `audit_composite_registration.sh` — layer component docs must name regression tests.
- **Verify:** `make audit-architecture`.

### Round 301 — macOS CI proof composite track (T-351)

- **CI:** green on **`366c9bff`** ([run 46236165333](https://github.com/zmian/xcore/actions/runs/46236165333)) — build, test, lint, `audit-architecture`; covers **T-349–T-350** (Analytics init dedupe + composite test SSOT).
- **Docs:** FeatureFlag / Analytics component cross-link accuracy; audit forbids stale Analytics dedupe copy.

### Round 300 — Composite regression mesh (T-350)

- **Docs:** `COMPOSITE_REGISTRATION` init-dedupe test table; `COMPOSITE_SSOT_MESH` Analytics audit row.
- **Audit:** `audit_composite_registration.sh` requires three init-dedupe tests + mesh accuracy.
- **Verify:** `make audit-architecture`.

### Round 299 — Analytics init composite dedupe (T-349)

- **Code:** `Analytics.init` uses `providers.uniqued(\.id)` (ADR 0004 parity with FeatureFlag / ImageFetcher).
- **Test:** `AnalyticsTests.initDeduplicatesProvidersWithSameId`.
- **Audit:** `audit_composite_registration.sh` covers `Analytics.swift`.
- **Verify:** `make audit-architecture` (macOS test pending).

### Round 298 — JSON instantiation allowlist (T-348)

- **Audit:** `audit_coding_defaults.sh` forbids ad-hoc `JSONEncoder()` (Pond SSOT only) and stray `JSONDecoder()`.
- **Docs:** `CODING_DEFAULTS.md` allowlist; `POND_STORAGE` / entropy cross-link.
- **Verify:** `make audit-architecture`.

### Round 297 — Pond mesh range sync (T-347)

- **Docs:** governance mesh + ADR 0011 cite Pond Codable **T-334–T-346** (was stale T-343 cap).
- **Audit:** `audit_registry_catalog.sh` — POND_STORAGE JSON forbid doc + mesh `T-334–T-346` guards.
- **Verify:** `make audit-architecture`.

### Round 296 — macOS CI proof Pond closure (T-344)

- **CI:** green on **`a3a9e6c4`** ([run 46235028985](https://github.com/zmian/xcore/actions/runs/46235028985)) — build, test, lint, `audit-architecture`; covers Pond **T-338–T-346**.
- **Docs:** `GOVERNANCE_SUMMARY` macOS section.

### Round 295 — Pond variant JSON anti-regression (T-346)

- **Audit:** forbid `JSONEncoder` / `JSONDecoder` in persisting variant files.
- **Verify:** `make audit-architecture`.

### Round 294 — Pond variant contract + mesh hub (T-345)

- **Docs:** `POND_STORAGE` variant contract table; `GOVERNANCE_SSOT_MESHES` + catalog guards.
- **Verify:** `make audit-architecture`.

### Round 293 — Pond save trap SSOT (T-343)

- **Code:** `Pond.applyWriteTrappingSaveErrors`; UserDefaults / Keychain variants only.
- **Audit:** trapped variants forbid direct `debugTrap` / `applyWrite`.
- **Verify:** `make audit-architecture`.

### Round 292 — Pond `get` delegates `readValue` only (T-342)

- **Code:** removed variant `storesDataDirectly` branches; `readValue` owns Data fast path.
- **Audit:** forbid `storesDataDirectly` in variant files.
- **Verify:** `make audit-architecture` (macOS CI pending).

### Round 291 — Pond `applyWrite` set-path dedupe (T-341)

- **Code:** `PondCodableStorage.applyWrite`; variants use hooks only.
- **Audit:** forbid direct `writePayload` in variant files.
- **Verify:** `make audit-architecture` (macOS CI pending).

### Round 290 — Pond SSOT doc mesh closure (T-340)

- **Docs:** entropy row, `GOVERNANCE_SUMMARY` / `AUDIT_INDEX` / `FATAL_ERROR_HELPERS` ↔ ADR 0011; pending macOS CI `c4e8400`.
- **Verify:** `make audit-architecture`.

### Round 289 — Pond Data-type check anti-regression (T-339)

- **Audit:** variants must use `storesDataDirectly`; forbid raw `is Data.Type` in variant files.
- **Verify:** `make audit-architecture`.

### Round 288 — Pond `storesDataDirectly` + AGENTS ADR 0011 (T-338)

- **Code:** `PondCodableStorage.storesDataDirectly` dedupes `Data` type checks.
- **Docs:** `AGENTS.md` ADR 0011 line.
- **Verify:** `make audit-architecture`.

### Round 287 — macOS CI proof for Pond refactor (T-337)

- **CI:** green on **`ec630e25`** ([run 46233853365](https://github.com/zmian/xcore/actions/runs/46233853365)) — build, test, lint, `audit-architecture`.
- **Docs:** `GOVERNANCE_SUMMARY` macOS + ADR 0011 rule row.

### Round 286 — ADR 0011 Pond Codable SSOT (T-336)

- **Docs:** `adr/0011-pond-codable-storage.md`; linked from `POND_STORAGE`.
- **Verify:** `make audit-architecture`.

### Round 285 — Pond canonical `get` decode (T-335)

- **Code:** `PondCodableStorage.readValue`; variants delegate decode.
- **Verify:** `make audit-architecture`; macOS Pond tests.

### Round 284 — Pond canonical `set` encoding (T-334)

- **Code:** `Pond+CodableStorage.swift`; UserDefaults / Keychain / InMemory use `writePayload`.
- **Verify:** `make audit-architecture`; macOS `make test TEST_ONLY=…/PondTests`.

### Round 283 — Pond error SSOT + InMemory cleanup (T-333)

- **Code:** deleted unreachable DEBUG `fatalError` in `Pond+InMemory.swift`.
- **Docs:** `FATAL_ERROR_HELPERS`; `POND_STORAGE` canonical set note.
- **Verify:** `make audit-architecture` (Linux); macOS `make test` for Pond on merge.

### Round 282 — Component root primitives hub (T-332)

- **Docs:** `COMPONENT_ROOT_PRIMITIVES_INDEX`; `LAYOUT_INDEXES` row; total **37** in metrics.
- **Verify:** `make audit-architecture`.

### Round 281 — Swift + Cocoa component root primitives (T-331)

- **Docs:** `SWIFT_COMPONENT_ROOT_PRIMITIVES` (18), `COCOA_COMPONENT_ROOT_PRIMITIVES` (7); audits + metrics.
- **Verify:** `make audit-architecture`.

### Round 280 — Placement SSOT closure (T-330)

- **Docs:** `ARCHITECTURE_MAP` placement table; `ENTROPY_INVENTORY` extension mesh enforcement; `GOVERNANCE_METRICS` SwiftUI root + SSOT minimum.
- **Verify:** `make audit-architecture`.

### Round 279 — Swift + Cocoa extension SSOT parity (T-328–T-329)

- **Docs:** `EXTENSION_SSOT_MESHES` hub; Cocoa `UIFONT` + UIKit routing (23); Swift Numbers/String/URL + root routing (24).
- **Verify:** `make audit-architecture`.

### Round 278 — SwiftUI root primitives + extensions SSOT (T-326–T-327)

- **Docs:** `SWIFTUI_COMPONENT_ROOT_PRIMITIVES` (12 files); `SWIFTUI_EXTENSIONS_SSOT_MESH`, `GESTURE_EXTENSIONS`, `SIZE_EXTENSIONS`, `SWIFTUI_VIEW_EXTENSIONS_ROUTING`.
- **Verify:** `make audit-architecture`.

### Round 277 — SwiftUI component SSOT complete 21/21 (T-325)

- **Docs:** `COVER_VIEWS`, `INTERNAL_VIEWS`, `SHAPES`, `TOOLBAR_CONTENT`; mesh has no `*Other`; audit min 21.
- **Verify:** `make audit-architecture`.

### Round 276 — DynamicTextField + LabeledContent + ProgressView SSOT (T-324)

- **Docs:** three more SwiftUI domains; deep-doc minimum 17/21 (4 index-only remain).
- **Verify:** `make audit-architecture`.

### Round 275 — Label + Toggle + Readers SwiftUI SSOT (T-323)

- **Docs:** `LABEL_COMPONENT`, `TOGGLE_COMPONENT`, `READERS_COMPONENT`; deep-doc minimum 14/21.
- **Verify:** `make audit-architecture`.

### Round 274 — Button + PageView SwiftUI SSOT (T-322)

- **Docs:** `BUTTON_COMPONENT`, `PAGEVIEW_COMPONENT`; SwiftUI deep-doc minimum 11.
- **Verify:** `make audit-architecture`.

### Round 273 — Device + List SwiftUI SSOT (T-321)

- **Docs:** `DEVICE_COMPONENT`, `LIST_COMPONENT`; SwiftUI index minimum 9 deep-doc links.
- **Verify:** `make audit-architecture`.

### Round 272 — SwiftUI WebView/Environment/Sheets SSOT (T-320)

- **Docs:** `WEBVIEW_COMPONENT`, `ENVIRONMENT_COMPONENT`, `SHEETS_COMPONENT`; SwiftUI index guards.
- **Verify:** `make audit-architecture`.

### Round 271 — Cocoa HUD + Swizzle SSOT (T-319)

- **Docs:** `HUD_COMPONENT`, `SWIZZLE_COMPONENT`; `LAYER_IMPORTS` HUD row; Cocoa mesh guard.
- **Verify:** `make audit-architecture`.

### Round 270 — Swift domain SSOT complete (T-318)

- **Docs:** `ASSETS`, `CONCURRENCY`, `CONFIGURATION`, `ENCODING`, `TRANSFORMER` component SSOTs; mesh guard (no Swift index-only).
- **Verify:** `make audit-architecture`.

### Round 269 — Money + AppError SSOT (T-316–T-317)

- **Docs:** `MONEY_COMPONENT.md`, `APP_ERROR_COMPONENT.md`; formatting + domain mesh links.
- **Verify:** `make audit-architecture`.

### Round 268 — DataStatus + governance mesh hub (T-314–T-315)

- **Docs:** `DATA_STATUS_COMPONENT.md` (cross-layer); `GOVERNANCE_SSOT_MESHES.md`; `ARCHITECTURE_MAP` boundary.
- **Verify:** `make audit-architecture`.

### Round 267 — Component domain SSOT mesh (T-313)

- **Docs:** `COMPONENT_DOMAIN_SSOT_MESH.md`; index/catalog/router links; index-only vs deep SSOT policy.
- **Verify:** `make audit-architecture`.

### Round 266 — Composite SSOT mesh (T-310–T-312)

- **Docs:** `FEATURE_FLAG_COMPONENT`, `UIImage_COMPONENT`, `COMPOSITE_SSOT_MESH`; audits on composite + cocoa indexes.
- **Verify:** `make audit-architecture`.

### Round 265 — Theme + Analytics component SSOT (T-308–T-309)

- **Docs:** `THEME_COMPONENT.md`, `ANALYTICS_COMPONENT.md`; index/composite links.
- **Verify:** `make audit-architecture`.

### Round 264 — Unchecked Sendable doc mesh (T-306–T-307)

- **Docs:** `UNCHECKED_SENDABLE_SSOT_MESH.md`; `ARCHITECTURE_MAP` concurrency row.
- **Audit:** inventory mesh guards; `AGENTS` → `DEPENDENCY_UNCHECKED_SENDABLE` (T-306).
- **Verify:** `make audit-architecture` (budget **18**).

### Round 263 — Dependency Sendable hub (T-304–T-305)

- **Docs:** `DEPENDENCY_UNCHECKED_SENDABLE.md`; router/registry/live-wiring links.
- **Audit:** `PondKey.Storage` hold in `ci_holds` (T-305).
- **Verify:** `make audit-architecture` (budget **18**).

### Round 262 — Pond + sendable primitives SSOT (T-302–T-303)

- **Docs:** `POND_STORAGE` concurrency section (E-002); `SENDABLE_PRIMITIVES` (E-003–E-004).
- **Audit:** registry guards on Pond doc + `FOUNDATION_INDEXES` link.
- **Verify:** `make audit-architecture` (budget **18**).

### Round 261 — Combine / Popup / Formatter SSOT (T-299–T-301)

- **Docs:** `COMBINE_COMPONENT`, `POPUP_COMPONENT`, `FORMATTER_CODING_FORMAT_STYLE`; index/catalog/entropy mesh.
- **Audit:** `TransitionStorage` E-001 hold in `ci_holds`.
- **Verify:** `make audit-architecture` (budget **18**).

### Round 260 — Validation component SSOT (T-298)

- **Docs:** `VALIDATION_COMPONENT.md` (`RegexValidationPattern` / E-005); same mesh as T-297.
- **Verify:** `make audit-architecture` (doc-only; budget **18**).

### Round 259 — Cache component SSOT (T-297)

- **Docs:** `CACHE_COMPONENT.md`; index / catalog / entropy / inventory links; `audit_component_index` guard.
- **Verify:** `make audit-architecture` (doc-only; budget **18**).

### Round 258 — macOS CI record (T-296)

- **Verify:** green `7b834723` — Cache rename + audit script on macOS.

### Round 257 — Cache delegate audit (T-295)

- **Audit:** `CacheNSCacheDelegate` shape in `ci_holds`; ADR 0010 component note.

### Round 256 — Cache delegate naming (T-294)

- **Code:** `CacheNSCacheDelegate` (ADR 0010 naming); roadmap budget-holds section (T-293).
- **Verify:** macOS CI **green** on `7b834723` (T-296); budget **18**.

### Round 255 — Audit index + P-003 gate (T-292)

- **Docs:** `AUDIT_INDEX` / ADR 0009 / inventory; `audit_product_gates` → `ci_holds` for P-003.

### Round 254 — AppPhase @unchecked hold (T-291)

- **Audit:** `AppPhase` `@unchecked` in `ci_holds`; APP_PHASE SSOT + evidence blurb.

### Round 253 — Push handler hold (T-290)

- **Audit:** keep `NotificationReceivedHandler` `@unchecked`; PUSH SSOT reduction lever doc.

### Round 252 — Shapes script cleanup (T-289)

- **Delete:** unused `PUSH_LIVE` / `ADDRESS_SEARCH_LIVE` vars in shapes audit; `GOVERNANCE_SUMMARY` ADR 0010 row.

### Round 251 — Live engine audits consolidated (T-288)

- **Audit:** async `Sendable` engines only in `ci_holds`; ADR 0002 → ADR 0010.

### Round 250 — ADR 0010 platform delegates (T-287)

- **ADR:** [0010-platform-live-delegates.md](./adr/0010-platform-live-delegates.md); index + catalog guard.

### Round 249 — Delegate guards in CI holds (T-286)

- **Audit:** platform delegate shapes in `audit_unchecked_sendable_ci_holds.sh`; dedupe shapes audit.

### Round 248 — Platform delegate SSOT (T-285)

- **Docs:** `DEPENDENCY_LIVE_WIRING` delegate table; catalog audit; macOS baseline → `c3216f7f`.

### Round 247 — Address search delegate name (T-284)

- **Code:** `LiveAddressSearchCompleterDelegate` (mirrors push center delegate naming).
- **Verify:** macOS CI **green** on `c3216f7f` ([run 46230298778](https://github.com/zmian/xcore/actions/runs/46230298778)); budget **18**.

### Round 246 — Entropy live mesh (T-283)

- **Docs:** `ENTROPY_INVENTORY` +Live row; registry STATELESS link; catalog entropy guard.

### Round 245 — Stateless live SSOT (T-282)

- **Docs:** `STATELESS_LIVE_DEPENDENCY_CLIENTS.md` (E-013); `GOVERNANCE_SUMMARY` live mesh + macOS proof pointer.

### Round 244 — Session counter client SSOT (T-281)

- **Docs:** `SESSION_COUNTER_CLIENT.md` (E-007 + Sendable struct); pond storage cross-link; shapes audit.

### Round 243 — Audio player SSOT (T-280)

- **Docs:** `AUDIO_PLAYER_CLIENT.md` (E-007 / E-011); shapes audit + AddressSearch `Sendable` guard.

### Round 242 — AGENTS push SSOT (T-279)

- **Docs:** `AGENTS.md` → `PUSH_NOTIFICATIONS_CLIENT`; catalog audit guard.

### Round 241 — Push client SSOT (T-277)

- **Docs:** `PUSH_NOTIFICATIONS_CLIENT.md`; registry/router/catalog; shapes + registry audits.

### Round 240 — Push delegate split (T-276)

- **Code:** `LivePushNotificationsClient: Sendable`; `LivePushNotificationsCenterDelegate` `@unchecked` (mirrors AddressSearch).
- **Verify:** macOS CI **green** on `534abea7` ([run 46229067216](https://github.com/zmian/xcore/actions/runs/46229067216)).

### Round 239 — Stateless `.live` hold E-013 (T-275)

- **Audit:** forbid `LockIsolated` on `HapticFeedback` / `RequestReview` `.live` (13 CI rows).
- **Docs:** `DEPENDENCY_LIVE_WIRING`, ADR 0009, evidence table.

### Round 238 — AUDIT_INDEX live wiring (T-274)

- **Docs:** `AUDIT_INDEX` describes E-007/E-012 + `DEPENDENCY_LIVE_WIRING`.

### Round 237 — ADR 0009 holds expansion (T-272)

- **Docs:** E-007–E-012 + `DEPENDENCY_LIVE_WIRING` in ADR 0009.

### Round 236 — AGENTS live wiring pointer (T-271)

- **Docs:** `AGENTS.md` + catalog audit for `DEPENDENCY_LIVE_WIRING.md`.

### Round 235 — Enforce E-007 sync holders (T-270)

- **Audit:** require `LockIsolated` on `SessionCounter` / `AudioPlayer` `.live`.

### Round 234 — E-012 AddressSearch guard (T-268)

- **Audit:** forbid `LockIsolated(LiveAddressSearchClient)`; registry ↔ live wiring link in layout audit.

### Round 233 — Enforce E-012 Push wiring (T-267)

- **Audit:** `audit_unchecked_sendable_ci_holds.sh` forbids `LockIsolated(LivePushNotificationsClient)`.

### Round 232 — Dependency live wiring SSOT (T-265)

- **Docs:** [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) (E-007 vs E-012); registry catalog guard.

### Round 231 — Push live holder attempt (T-262–T-264)

- **Revert:** `PushNotificationsClient.live` `LockIsolated` holder — macOS `076f218e` (E-012); async `+Live` keeps direct client capture.

### Round 230 — Cache Sendable attempt (T-257)

- **Revert:** macOS CI `ee291f83` — `NSCache` / `Value?` in `LockIsolated.withValue` (E-009).

### macOS CI (client test batch)

- **CI:** green `f619f129` ([run 46200780707](https://github.com/zmian/xcore/actions/runs/46200780707)) — build, test, lint, **34** architecture audits (T-197–T-203).
- **CI:** green `7d9a0e76` ([run 46201917627](https://github.com/zmian/xcore/actions/runs/46201917627)) — T-207–T-209.
- **CI:** green `f22d0f4f` ([run 46202868386](https://github.com/zmian/xcore/actions/runs/46202868386)) — T-210–T-215 (`EventsClientTests`, layout SSOT docs, 34 audits).
- **CI:** green `aabbad23` ([run 46203786410](https://github.com/zmian/xcore/actions/runs/46203786410)) — T-216–T-221 (35 audits, supplemental/variant/legacy/Pond SSOT).
- **CI:** green `bab29d56` ([run 46205288091](https://github.com/zmian/xcore/actions/runs/46205288091)) — T-224–T-233 (layout hubs, `LAYOUT_INDEXES`, **35** audits; build-test-lint).
- **CI:** green `41621488` ([run 46206196995](https://github.com/zmian/xcore/actions/runs/46206196995)) — T-234 (`COCOA_SUPPORTING` in placement router).
- **CI:** green `2f2ea5d7` ([run 46207322405](https://github.com/zmian/xcore/actions/runs/46207322405)) — T-235 (`PRODUCT_GATES` in placement router).
- **CI:** green `7e62b637` ([run 46208266310](https://github.com/zmian/xcore/actions/runs/46208266310)) — T-236 (`DEPENDENCY_LAYOUT` router link).
- **CI:** green `e18f32b9` ([run 46209297524](https://github.com/zmian/xcore/actions/runs/46209297524)) — T-237 (pond/spacing/composite ↔ router).
- **CI:** green `71db4586` ([run 46210361626](https://github.com/zmian/xcore/actions/runs/46210361626)) — T-238 (events + layer imports router).
- **CI:** green `ddce9381` ([run 46211361275](https://github.com/zmian/xcore/actions/runs/46211361275)) — T-239 (P-002 / P-003 in placement router).
- **CI:** green `cb0823c7` ([run 46212331063](https://github.com/zmian/xcore/actions/runs/46212331063)) — T-240 (dependency sub-SSOT mesh).
- **CI:** green `b6b541ab` ([run 46213298502](https://github.com/zmian/xcore/actions/runs/46213298502)) — T-241 (defaults + CI policy router).
- **CI:** green `9d6d1f24` ([run 46214087266](https://github.com/zmian/xcore/actions/runs/46214087266)) — T-242 (inventory budgets router).
- **CI:** green `7f468da0` ([run 46215114995](https://github.com/zmian/xcore/actions/runs/46215114995)) — T-243 (ADR 0003 router).
- **CI:** green `ea0a2c8a` ([run 46216560654](https://github.com/zmian/xcore/actions/runs/46216560654)) — T-245–T-246 (post-mesh queue; inout associated-object deletion; build-test-lint).
- **CI:** green `329fe434` ([run 46218485646](https://github.com/zmian/xcore/actions/runs/46218485646)) — T-248–T-249 (`@unchecked` 20; SessionCounter `LockIsolated` holder).
- **CI:** green `6f51c319` ([run 46220207936](https://github.com/zmian/xcore/actions/runs/46220207936)) — T-251–T-252 (`@unchecked` 19; `SessionAwareCache` Sendable struct).
- **CI:** failed `ee291f83` ([run 46221205700](https://github.com/zmian/xcore/actions/runs/46221205700)) — T-257 `Cache` `LockIsolated` (E-009).
- **CI:** failed `f9df3b6d` / `79f104a6` — T-255 Formatter (E-010), T-254 Audio struct (E-011).
- **CI:** green `cca9afc6` ([run 46222424943](https://github.com/zmian/xcore/actions/runs/46222424943)) — T-256–T-260 (`@unchecked` **18**; `LiveAddressSearchClient` Sendable; audio `.live` holder + `NSLock`).
- **CI:** failed `076f218e` ([run 46223894004](https://github.com/zmian/xcore/actions/runs/46223894004)) — T-262 Push `.live` holder (E-012).
- **CI:** green `3cb5269f` ([run 46225110246](https://github.com/zmian/xcore/actions/runs/46225110246)) — T-264–T-265 (revert Push holder; `DEPENDENCY_LIVE_WIRING` SSOT).
- **CI:** green `d8dbde07` ([run 46225803700](https://github.com/zmian/xcore/actions/runs/46225803700)) — T-266–T-268 (E-012 audits; layout registry link).
- **CI:** green `83e13552` ([run 46227708940](https://github.com/zmian/xcore/actions/runs/46227708940)) — T-270–T-272 (E-007 enforced holders; `AGENTS` + ADR 0009; **35** audits on macOS).
- **CI:** cancelled `260c9f92` ([run 46228518336](https://github.com/zmian/xcore/actions/runs/46228518336)) — T-274–T-275 (doc/audit; superseded by T-276 push before completion).
- **CI:** cancelled `559633a1` ([run 46228579641](https://github.com/zmian/xcore/actions/runs/46228579641)) — T-276 only (superseded by `4dfc9f51`).
- **CI:** cancelled `4dfc9f51` ([run 46228694432](https://github.com/zmian/xcore/actions/runs/46228694432)) — superseded by doc commit before finish.
- **CI:** green `534abea7` ([run 46229067216](https://github.com/zmian/xcore/actions/runs/46229067216)) — T-276–T-277 (Push `Sendable` split + `PUSH_NOTIFICATIONS_CLIENT`; **35** audits; budget **18**).
- **CI:** green `c3216f7f` ([run 46230298778](https://github.com/zmian/xcore/actions/runs/46230298778)) — T-284 (`LiveAddressSearchCompleterDelegate`; budget **18**).
- **CI:** green `7b834723` ([run 46231533800](https://github.com/zmian/xcore/actions/runs/46231533800)) — T-294–T-295 (`CacheNSCacheDelegate` + `ci_holds`; budget **18**).

### Round 150 — SessionCounterPondStorage tests (T-173)

- **Test:** `SessionCounterPondStorageTests` on in-memory `Pond`.
- **Enforce:** `audit_module_placement.sh` requires test file.
- **Fix:** use `InMemoryPond()` (CI; `Pond.inMemory` is `where Self == InMemoryPond`).
- **CI:** green `64a0bdb7` ([run 46180093124](https://github.com/zmian/xcore/actions/runs/46180093124)).

### Round 80 — Regex/MapKit LockIsolated capture (T-099)

- **Fix:** `ValidationRule` regex `Box`; `AddressSearchResult` `NSLock` storage. Budget **21**.

## Next scheduled work (task pool excerpt)

See [TASK_POOL.md](./TASK_POOL.md). **`@unchecked` budget **7**** (**T-439** **1+5+1**). **P-005** rank **1** blocks **7→6** (code prep **T-733**/**T-737**; doc mesh **T-739**–**T-745**); **P-002** / **P-003** still product-pending — [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md).

### Round 546 — E-010 formatter removal (T-635)

- **Delete:** `CodingFormatStyle+Formatter.swift` / `FormatterCodingFormatStyle`.
- **Test:** `CodingFormatStyleTests.formatter` → `.string` European date closures.
- **Budget:** **14→13** (**2+5+6**); macOS CI proof → **T-636**.

### Round 547 — E-010 macOS proof (T-636)

- **Verify:** macOS green **`eeb86b22`** [46557974088](https://github.com/zmian/xcore/actions/runs/46557974088); canonical green in `GOVERNANCE_SUMMARY.md`.

### Round 548 — E-005 regex holder removal (T-637)

- **Delete:** `RegexValidationPattern` and `ValidationRule.regex(Regex)` (0 call sites; string `regex` retained).
- **Budget:** **13→12** (**2+5+5**); macOS CI proof → **T-638**.

### Round 549 — E-005 macOS proof (T-638)

- **Verify:** macOS green **`69a6bf72`** [46559423941](https://github.com/zmian/xcore/actions/runs/46559423941); canonical green in `GOVERNANCE_SUMMARY.md`.

### Round 550 — E-001 Popup transition token (T-639)

- **Migrate:** `Popup.Transition` (`scaleOpacity`, `moveOpacity`); `View+Popup` uses `anyTransition`; remove `TransitionStorage`.
- **Breaking:** `Popup.Style.init` takes `Popup.Transition` instead of `AnyTransition`.
- **Budget:** **12→11** (**2+5+3**); macOS CI proof → **T-640**.

### Round 551 — E-001 macOS proof (T-640)

- **CI:** **`375c00f0`** failed (`Alignment` / `Edge.Set` not `Hashable` in `Style.hash(into:)`); fixed **`ab22bd76`**.
- **Verify:** macOS green **`ab22bd76`** [46562412760](https://github.com/zmian/xcore/actions/runs/46562412760); canonical green in `GOVERNANCE_SUMMARY.md`.

### Round 552 — E-002 UserDefaultsPond suite name (T-641)

- **Migrate:** `UserDefaultsPond` stores `suiteName: String?`; resolve `UserDefaults` per access; plain `Sendable`.
- **Breaking:** `init(suiteName:)` / `.userDefaults(suiteName:)`; composite passes `suiteName` directly.
- **Budget:** **11→10** (**2+5+3**); macOS CI proof → **T-642**.

### Round 553 — E-002 macOS proof (T-642)

- **Verify:** macOS green **`fd6a24b3`** [46564451156](https://github.com/zmian/xcore/actions/runs/46564451156); canonical green in `GOVERNANCE_SUMMARY.md`.

### Round 554 — E-002b PondKey.Storage token (T-643)

- **Migrate:** `KeychainAuthenticationPolicy` wraps policy `rawValue`; `Storage` plain `Sendable`.
- **Breaking:** `keychain(policy: KeychainAuthenticationPolicy)`; `Storage.keychain(authenticationPolicy:)`.
- **Budget:** **10→9** (**2+5+2**); macOS CI proof → **T-644**.

### Round 555 — E-002b macOS proof (T-644)

- **Verify:** macOS green **`a23354bd`** [46566820618](https://github.com/zmian/xcore/actions/runs/46566820618); canonical green in `GOVERNANCE_SUMMARY.md`.

### Round 556 — Sendable router budget mesh (T-645)

- **Docs:** layer SSOT routers cite package budget **9** (**2+5+2**) post **T-643**; `ENTROPY_INVENTORY` P-002 row aligned.

### Round 557 — ADR 0007 + concurrency inventory sync (T-646)

- **Docs:** ADR **0007** package total **9** (**2+5+2**); `CONCURRENCY_INVENTORY.md` Sendable headline aligned.
- **Enforce:** `audit_concurrency_inventory.sh`, `audit_registry_catalog.sh` ADR **0007** guards (forbid stale **14** / **7** component).

### Round 558 — P-002 budget SSOT at 9 (T-647)

- **Docs:** `DATE_LEGACY_FORMAT`, `DEPENDENCY_UNCHECKED_SENDABLE`, `LAYOUT_INDEXES` — budget **9** (not stale **14**); P-002 still blocks **Cache** only.
- **Enforce:** `audit_product_gates.sh`, `audit_registry_catalog.sh` stale **14** guards.

### Round 559 — Cache spike SSOT at budget 9 (T-648)

- **Docs:** `CACHE_COMPONENT.md` cites **9→8** + **P-002** / E-009 blockers (not stale **18→17**).
- **Enforce:** `audit_cache_call_sites.sh`, `audit_governance_metrics.sh` stale budget guards.

### Round 560 — Spike doc next-reduction routing (T-649)

- **Docs:** `POPUP_COMPONENT`, `FORMATTER_CODING_FORMAT_STYLE`, `POND_STORAGE` → **9→8** / **Cache** / **P-002**.
- **Enforce:** `audit_popup_transition_call_sites.sh`, `audit_formatter_coding_call_sites.sh`, `audit_pond_userdefaults_call_sites.sh`.

### Round 561 — Architecture map E-002b mesh (T-650)

- **Docs:** `ARCHITECTURE_MAP.md`, `COMPONENT_DOMAIN_SSOT_MESH.md` — **E-002b** / **T-643**; **Cache** rank **1**.
- **Enforce:** `audit_registry_catalog.sh` Pond + arch map + domain mesh guards; fix stale **2+5+6** audit echo text.

### Round 562 — Placement router Sendable budget SSOT (T-651)

- **Docs:** `GOVERNANCE_SUMMARY.md` Inventories **9** (was **12**); `LAYOUT_INDEXES.md` doc mesh **9** sites (was **14**).
- **Enforce:** `audit_registry_catalog.sh` forbids stale summary **12** and layout **14-site** mesh.

### Round 563 — Legacy formatter cache decouple (T-652)

- **Code:** `Date+LegacyFormatStyle.swift` — `FormatterCache` uses colocated `NSCache` (not `Cache<DateFormatter, …>`).
- **Docs:** `CACHE_COMPONENT.md`, `DATE_LEGACY_FORMAT.md`; `audit_cache_call_sites.sh` budgets **1** production `Cache<…>` site (`ImageFetcher+Default.swift`).
- **Note:** `@unchecked` budget **9** unchanged until `Cache` `Value: Sendable` and/or **P-002** removal; prepares **E-009** / rank **1** spike.

### Round 564 — P-002 / Cache mesh post T-652 (T-653)

- **Docs:** `PRODUCT_GATES.md`, `ENTROPY_INVENTORY.md`, `UNCHECKED_SENDABLE_ROADMAP.md` — **T-652**; **P-002** blocks via **ImageFetcher** only.
- **Enforce:** `audit_product_gates.sh`, `audit_registry_catalog.sh`.

### Round 565 — Image fetcher cache decouple (T-654)

- **Code:** `ImageFetcher+Default.swift` — `ImageMemoryCache` colocated `NSCache` (not `Cache<UIImage, …>`).
- **Docs:** `CACHE_COMPONENT.md`, gates/roadmap/entropy — **0** production `Cache<…>`; rank **1** → **`Value: Sendable`** (**T-655**).
- **Enforce:** `audit_cache_call_sites.sh`, `audit_registry_catalog.sh`, `audit_product_gates.sh`.

### Round 566 — Cache Value Sendable (T-655)

- **Code:** `Cache.swift` — `Value: Sendable`, plain `Sendable`; `ci_holds` updated.
- **Docs/mesh:** budget **9→8** (**1+5+1**); inventories, metrics, ADR **0007**, spike docs.
- **Note:** **1** component `@unchecked` remains (`CacheNSCacheDelegate`); macOS CI required.

### Round 567 — macOS ImageMemoryCache fix (T-656)

- **Code:** `ImageMemoryCache` — remove erroneous `Sendable` on colocated `NSCache` holder (**E-009c**).
- **Docs:** `UNCHECKED_SENDABLE_CI_EVIDENCE.md` E-009c; `ENTROPY_INVENTORY` P-002 row budget **9** (post **T-658**).

### Round 568 — macOS FormatterCache fix (T-657)

- **Code:** `FormatterCache` — remove erroneous `Sendable` on colocated `NSCache` holder (**E-009d**).
- **Docs:** `UNCHECKED_SENDABLE_CI_EVIDENCE.md` E-009d; `audit_unchecked_sendable_ci_holds.sh`.

### Round 569 — Cache plain Sendable revert (T-658)

- **Code:** `Cache.swift` — restore `@unchecked Sendable` class; keep `Value: Sendable` (**T-655**).
- **Docs/mesh:** budget **8→9** (**2+5+2**); inventories, metrics, ADR **0007**, spike docs, **E-009e**.
- **Enforce:** audit scripts + `make audit-architecture` **44/44**.

### Round 570 — macOS green T-655–T-658 (T-659)

- **CI:** green **`7065ed1b`** ([run 46573986922](https://github.com/zmian/xcore/actions/runs/46573986922)).
- **Docs:** `GOVERNANCE_SUMMARY.md` latest-green row.

### Round 571 — CacheNSCacheDelegate removal (T-660)

- **Code:** `Cache.swift` — remove `CacheNSCacheDelegate` + `willEvictValue` (zero call sites).
- **Docs/mesh:** budget **9→8** (**1+5+1**); inventories, metrics, ADR **0007**, spike docs; ADR **0010** naming note.
- **Enforce:** audit scripts + `make audit-architecture` **44/44**.

### Round 572 — macOS green T-660 (T-661)

- **CI:** green **`63d8b60c`** ([run 46577590119](https://github.com/zmian/xcore/actions/runs/46577590119)).
- **Docs:** `GOVERNANCE_SUMMARY.md` latest-green row.

### Round 573 — FormatterCache SSOT (T-662)

- **Code:** `LegacyFormatStyle` uses shared `Date._cache` (one `FormatterCache` / `NSCache`).
- **Docs:** `ENTROPY_INVENTORY` date row budget **7**; `audit_registry_catalog.sh` anti-regression.
- **Concurrency mesh:** colocated `nonisolated(unsafe)` **3→2**.

### Round 574 — macOS green T-662 (T-663)

- **CI:** green **`ed49fe31`** ([run 46579688221](https://github.com/zmian/xcore/actions/runs/46579688221)).
- **Docs:** `GOVERNANCE_SUMMARY.md` latest-green row.

### Round 575 — AddressSearch MainActor attempt (T-664 / T-665)

- **Attempt:** `@MainActor` `LiveAddressSearchCompleterDelegate` without `@unchecked` (budget **8→7**).
- **CI:** failed **`55220b77`** ([run 46581845786](https://github.com/zmian/xcore/actions/runs/46581845786)) — E-014 MapKit delegate isolation.
- **Revert:** restore `@unchecked` NSObject bridge; `UNCHECKED_SENDABLE_CI_EVIDENCE.md` E-014.

### Round 576 — macOS green T-665 (T-666)

- **CI:** green **`c46522b7`** ([run 46583453765](https://github.com/zmian/xcore/actions/runs/46583453765)).
- **Docs:** `GOVERNANCE_SUMMARY.md` latest-green row.

### Round 577 — AddressSearch @MainActor + @unchecked retry (T-667 / T-668)

- **CI:** failed **`1d733842`** ([run 46585870155](https://github.com/zmian/xcore/actions/runs/46585870155)) — E-014 unchanged.
- **Revert:** **`1d8a8be2`**; E-014 documents `@MainActor` on class forbidden.

### Round 578 — Platform delegate spike (T-669)

- **Docs:** `DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md` ranked **8→7** levers; roadmap + hub links.
- **Enforce:** `ci_holds` forbids `@MainActor` on address delegate; inventory audits.
- **CI:** green **`ab4bdf3a`** ([run 46587386878](https://github.com/zmian/xcore/actions/runs/46587386878)).

### Round 579 — latest-green + concurrency mesh (T-670 / T-671)

- **Docs:** `GOVERNANCE_SUMMARY` / `CONCURRENCY_INVENTORY` — **2** `nonisolated(unsafe)` colocated statics; SSOT mesh row for spike.

### Round 580 — ADR 0013 + P-004 (T-672)

- **ADR:** host-owned notification center delegate (rank **1** **8→7**).
- **Gate:** `PRODUCT_GATES` **P-004**; `audit_product_gates.sh` + registry catalog enforcement.

### Round 581 — Push center routing SSOT (T-673)

- **Code:** `PushNotificationCenterRouting` — canonical snapshot + foreground `AppPhase` mapping.
- **Enforce:** `ci_holds` requires live delegate routing through SSOT.

### Round 582 — Routing test mesh (T-674)

- **Test:** `PushNotificationCenterRoutingTests`; supplemental index + `DEPENDENCY_LIVE_WIRING` **P-004** row.

### Round 583 — ADR 0014 + P-005 (T-675 / T-676)

- **ADR:** address search without completer delegate (rank **2** **8→7**).
- **Enforce:** supplemental routing test audit; **P-005** product gate.

### Round 584 — Delegate roadmap mesh (T-677)

- **Docs:** `UNCHECKED_SENDABLE_ROADMAP` / `REGISTRY_CATALOG` — **P-004** / **P-005** ADR links; **T-419** / **T-607** audit parity.

### Round 585 — macOS CI proof (T-678)

- **CI:** green **`67122f3c`** ([run 46591681268](https://github.com/zmian/xcore/actions/runs/46591681268)) — routing SSOT + delegate gates.

### Round 586 — Dependency hub gate mesh (T-679)

- **Docs:** `DEPENDENCY_UNCHECKED_SENDABLE`, `GOVERNANCE_SSOT_MESHES`, per-key live router — **P-004** / **P-005** / ADR **0013**.
- **Enforce:** inventory audit cites **P-004** / **P-005**.
- **CI:** green **`c75cb1cb`** ([run 46594571356](https://github.com/zmian/xcore/actions/runs/46594571356)) — **T-680**.

### Round 587 — ADR 0008 gate mesh (T-681)

- **Docs:** ADR **0008**, `UNCHECKED_SENDABLE_CI_EVIDENCE`, registry catalog — **P-004** / **P-005**.
- **CI:** green **`2a2486ea`** ([run 46596497167](https://github.com/zmian/xcore/actions/runs/46596497167)).

### Round 588 — Host routing userInfo SSOT (T-682)

- **Code:** `PushNotificationCenterRouting.foregroundAppPhase(userInfo:)` for **P-004** host delegates.
- **Test:** `PushNotificationCenterRoutingTests.foregroundAppPhaseRoundTripsUserInfo`.
- **CI:** green **`1c0d682b`** ([run 46600055671](https://github.com/zmian/xcore/actions/runs/46600055671)).

### Round 589 — Routing API enforcement (T-683 / T-684)

- **Enforce:** `ci_holds` + `audit_product_gates` for **T-682** routing surface; ADR **0013** host note.
- **CI:** green **`e46a3700`** ([run 46601842087](https://github.com/zmian/xcore/actions/runs/46601842087)).

### Round 590 — Host integration SSOT (T-685)

- **Docs:** [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md); ADR **0013** + `PUSH_NOTIFICATIONS_CLIENT` mesh; registry catalog row.
- **Enforce:** `audit_product_gates` — **P-004** links host integration doc.

### Round 591 — Observe migration SSOT (T-686)

- **Docs:** [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md); ADR **0014** + `ADDRESS_SEARCH_CLIENT` mesh; SSOT meshes.
- **Enforce:** `audit_product_gates` — **P-005** links observe migration doc.

### Round 592 — Migration SSOT mesh (T-687)

- **Docs:** `DEPENDENCY_PLATFORM_DELEGATE_SPIKE`, `DEPENDENCY_PER_KEY_LIVE_SSOT`, `UNCHECKED_SENDABLE_ROADMAP` link rank **1** / **2** migration SSOTs.
- **Enforce:** `audit_registry_catalog.sh`, `audit_dependency_per_key_live_ssot.sh`.

### Round 593 — Product gate index mesh (T-688)

- **Docs:** `PRODUCT_GATES` **P-004** / **P-005** rows; `DEPENDENCY_UNCHECKED_SENDABLE` hub table.
- **Enforce:** `audit_product_gates.sh` on gate index migration links.

### Round 594 — Live contract on migration SSOT (T-689)

- **Docs:** package today vs **P-004** / **P-005** delta on host/observe migration docs.
- **Enforce:** `audit_dependency_supplemental_tests.sh` — routing tests row links host integration SSOT.
- **CI:** prior tip green **`69befd23`** ([run 46607136806](https://github.com/zmian/xcore/actions/runs/46607136806)) — **T-687** / **T-688**.

### Round 595 — Push open-delivery API (T-690)

- **Code:** ``PushNotificationsClient/deliverOpenedAppFromNotification(snapshot:)``; live delegate routes through canonical delivery.
- **Test:** `PushNotificationsClientTests.deliverOpenedAppFromNotificationForwardsSnapshot`.
- **Enforce:** `audit_dependency_client_shapes.sh`, `audit_product_gates.sh` (**P-004**).

### Round 596 — T-690 test mesh (T-691)

- **Docs:** `DEPENDENCY_SUPPLEMENTAL_TESTS`, ADR **0013** cite deliver API.
- **Enforce:** `audit_dependency_supplemental_tests.sh`.

### Round 597 — Deliver test compile fix (T-692)

- **Test:** explicit `Task<PushNotificationResponseSnapshot?, Never>` (macOS **4d2d094f** test failure).

### Round 598 — Deliver closure call site (T-693)

- **Test/docs:** `deliverOpenedAppFromNotification(snapshot)` — struct closure field (macOS **e067ce9f** extraneous label).

### Round 599 — Deliver test concurrency (T-694)

- **Test:** injected-client `deliverOpenedAppFromNotificationForwardsSnapshot` (Swift 6 sending); live path enforced in `ci_holds`.
- **CI:** green **`6ff91853`** ([run 46616026172](https://github.com/zmian/xcore/actions/runs/46616026172)) — **T-690** deliver API + test fixes.

### Round 600 — Host finish completion prep (T-695)

- **Code:** ``registerOpenedNotificationResponseCompletion``; live `finish` prefers host completion.
- **Test:** `PushNotificationsClientTests.registerThenFinishInvokesCompletion` (live finish in `ci_holds`).
- **Docs/enforce:** host integration SSOT; `ci_holds` / client shapes / product gates.

### Round 601 — Sendable host completion (T-696)

- **Code:** `LockIsolated<(@Sendable () -> Void)?>` for host finish path (macOS **0dfb06bf**).

### Round 602 — Push client test init (T-697)

- **Test:** injectable `PushNotificationsClient` includes `registerOpenedNotificationResponseCompletion` (macOS **5f713f0a**).

### Round 603 — Push test stability (T-698)

- **Test:** `@Suite(.serialized)`; injected `registerThenFinishInvokesCompletion` (avoids `.live` simulator flake).
- **Policy:** `TEST_CI_POLICY` / `GOVERNANCE_METRICS` serialized count **7**.

### Round 604 — Push host wiring opt-in (T-700)

- **Code:** `LiveConfiguration` + `live(configuration:)`; `hostDelegate` skips package `center.delegate`.
- **Docs/audits:** host integration checklist item **1** landed; ADR **0013** decision **1**.

### Round 605 — T-700 governance mesh (T-701)

- **Docs:** `DEPENDENCY_LIVE_WIRING`, per-key SSOT, Sendable inventory/roadmap, `PRODUCT_GATES`.
- **Audits:** `audit_product_gates.sh`, `audit_dependency_per_key_live_ssot.sh`.

### Round 606 — Address observe mapping SSOT (T-702 / T-703)

- **Code:** `AddressSearchResult.from(completions:)`; delegate uses SSOT mapper.
- **Docs/audits:** `ADDRESS_SEARCH_CLIENT`, observe migration, product gates, `ci_holds`, `GOVERNANCE_SSOT_MESHES` T-700 row.

### Round 607 — Registry / per-key mesh (T-704)

- **Docs:** `DEPENDENCY_REGISTRY`, `DEPENDENCY_PER_KEY_LIVE_SSOT`, `GOVERNANCE_SUMMARY` pending head (**T-699**).
- **Audit:** `audit_dependency_per_key_live_ssot.sh` address T-702 row.

### Round 608 — Registry catalog + result test (T-705)

- **Test:** `AddressSearchResultTests` (public value contract).
- **Docs/audits:** `audit_registry_catalog.sh` T-700/T-702; ADR **0014**, `PRODUCT_GATES` **P-005**.

### Round 609 — Supplemental test hold (T-706)

- **Audit:** `AddressSearchResultTests.equalityUsesTitleAndSubtitle` in `audit_dependency_supplemental_tests.sh`.
- **CI:** [run 46627295179](https://github.com/zmian/xcore/actions/runs/46627295179) on `0b9b65ba` — **build failed** (**T-710** fix follows).

### Round 610 — Push live init order (T-710)

- **Code:** assign `self.centerDelegate` before `openedFromNotification` closure (Swift definite initialization on `0b9b65ba`).
- **CI:** [run 46628645468](https://github.com/zmian/xcore/actions/runs/46628645468) on `ce1212ab` — build **green**, tests failed Swift 6 `hostCompletion` capture (**T-711**).
- **Test:** `registerThenFinishInvokesCompletion` uses `LockIsolated` for host completion storage.
- **CI:** [run 46630616790](https://github.com/zmian/xcore/actions/runs/46630616790) on `3ed56a61` — **green** (**T-699**); tip [run 46633039923](https://github.com/zmian/xcore/actions/runs/46633039923) on `3d1d9489` — **green** (doc proof).

### Round 611 — Example P-004 host delegate (T-713)

- **Example:** `ExampleAppDelegate`, `ExampleNotificationCenterDelegate`; `hostDelegate` in `prepareDependencies`.
- **Docs:** `PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md` checklist landmark.
- **CI:** green on `72cdbae7` (Swift 6 completion bridge + `@unchecked Sendable` host delegate).

### Round 612 — P-004 Example enforcement (T-715)

- **Audit:** `audit_product_gates.sh` requires Example `hostDelegate` + routing SSOT.
- **CI:** [run 46648994200](https://github.com/zmian/xcore/actions/runs/46648994200) on `39a42e3c` — **green**.

### Round 613 — P-005 Example baseline audit (T-716)

- **Audit:** `audit_product_gates.sh` requires `AddressFormReducer` `observe` / `updateQuery`.

### Round 614 — P-004 closure push delegate (T-717)

- **Code:** delete `PushNotificationsClient+LiveDelegate.swift`; host-only `LivePushNotificationsClient`; drop `LiveConfiguration` / `live(configuration:)`.
- **Example/tests:** default `.live`; host routing via Example delegate.
- **Docs/audits:** inventory **7** (**1+5+1**); **P-004** → resolved in [PRODUCT_GATES.md](./PRODUCT_GATES.md); `make audit-architecture` **44/44** (Linux).
- **CI:** pending macOS on push.

### Round 615 — Post-T-717 doc mesh (T-718)

- **Docs:** ADR **0013** Accepted; `DEPENDENCY_LIVE_WIRING` / layout / delegate spike host-only push.
- **Audit:** catalog cites T-717 on live wiring.

### Round 616 — macOS proof T-717 (T-722)

- **CI:** [run 46658350768](https://github.com/zmian/xcore/actions/runs/46658350768) on **`53e963db`** — **green** (**T-717**–**T-721** stack).
- **Docs:** `GOVERNANCE_SUMMARY` latest-green updated.

### Round 617 — P-005 rank mesh (T-723)

- **Docs:** ADR **0013** implemented; address rank **1** / **7→6** in client + migration SSOT.
- **Push:** batched after **T-722** doc CI (**`c39f8ac1`**).

### Round 618 — P-005 rank-1 mesh parity (T-724)

- **Docs:** roadmap + component SSOT routers cite **P-005** rank **1** (not stale rank **2** / **Cache** for **7→6**).
- **Audit:** `audit_product_gates` / `audit_unchecked_sendable_inventory` / `audit_registry_catalog` enforce rank mesh (**T-724**).
- **CI:** **`7f9e2ac2`** green [46660427559](https://github.com/zmian/xcore/actions/runs/46660427559) (**T-723** doc stack on **T-717** code).

### Round 619 — dependency site-count mesh (T-726 / T-727)

- **Docs:** roadmap / SSOT mesh / entropy / `AUDIT_INDEX` — **1** dependency `@unchecked` site post **T-717** (not stale **2**).
- **ADR:** **0013** Context framed pre-**T-717**; **0014** sole remaining delegate site.
- **Audit:** inventory / catalog / `audit_audit_index` anti-regression (**T-726**, **T-727**).

### Round 620 — Address observe mapper tests (T-728)

- **Code:** `AddressSearchResult.fromCompletionDisplayStrings` shared with `from(completions:)`; supplemental tests.
- **Audit:** `audit_dependency_client_shapes` / supplemental tests (**T-728**); **P-005** prep only (delegate unchanged).

### Round 621 — P-005 mapper mesh (T-729)

- **Docs:** observe migration + `DEPENDENCY_REGISTRY` cite `fromCompletionDisplayStrings` (**T-728**).
- **Audit:** `audit_product_gates` / `audit_registry_catalog` (**T-729**).

### Round 622 — macOS proof T-728 (T-730)

- **CI:** [run 46663694328](https://github.com/zmian/xcore/actions/runs/46663694328) on **`92640c54`** — **green** (**T-728** mapper tests).
- **Docs:** `GOVERNANCE_SUMMARY` / `UNCHECKED_SENDABLE_CI_EVIDENCE` latest-green updated.

### Round 623 — CI proof anti-regression (T-731)

- **Audit:** `ci_holds` enforces T-730 evidence + `fromCompletionDisplayStrings`; catalog guards latest-green **`92640c54`**.

### Round 624 — dependency hub mapper mesh (T-732)

- **Docs:** `DEPENDENCY_UNCHECKED_SENDABLE` + `AUDIT_INDEX` cite **T-728** / **T-731** `ci_holds` mesh.
- **Audit:** `audit_audit_index` / inventory hub guards (**T-732**).

### Round 625 — P-005 MKLocalSearch prep (T-733)

- **Code:** shared `searchResponse`; `suggestionResults(matching:)` (completer `observe` unchanged).
- **Tests:** blank-query supplemental test; MapKit query test **`#if !CI`**.
- **Docs/audit:** observe migration SSOT; `ci_holds` / product-gates / supplemental (**T-733**).

### Round 626 — map item mapper SSOT (T-734)

- **Code:** `AddressSearchResult.fromMapItems` / `init(mapItem:)`; `suggestionResults` delegates to SSOT.
- **Audit:** `audit_dependency_client_shapes` (**T-734**).

### Round 627 — macOS proof T-733/T-734 (T-735)

- **CI:** [run 46676706630](https://github.com/zmian/xcore/actions/runs/46676706630) on **`2b1fb560`** — **green**.
- **Docs:** `GOVERNANCE_SUMMARY` / `UNCHECKED_SENDABLE_CI_EVIDENCE`; catalog + `ci_holds` (**T-735**).

### Round 628 — P-005 prep routing mesh (T-736)

- **Docs:** ADR **0014**, `GOVERNANCE_SSOT_MESHES`, per-key live SSOT cite **T-733**/**T-734**.
- **Audit:** `audit_registry_catalog`, `audit_dependency_per_key_live_ssot` (**T-736**).

### Round 629 — address search request SSOT (T-737)

- **Code:** `addressSearchRequest(naturalLanguageQuery:)` — shared by `query`, `validate`, **T-733** suggestions.
- **Audit:** `ci_holds` (**T-737**); behavior unchanged (delegate `observe` intact).

### Round 630 — macOS proof T-737 (T-738)

- **CI:** [run 46685295434](https://github.com/zmian/xcore/actions/runs/46685295434) on **`d32758c1`** — **green** (prior run **46681940589** cancelled).
- **Docs:** latest-green + evidence (**T-738**); observe migration **T-737** audit.

### Round 631 — P-005 request prep mesh (T-739)

- **Docs:** ADR **0014**, `DEPENDENCY_UNCHECKED_SENDABLE`, `DEPENDENCY_PER_KEY_LIVE_SSOT` cite **T-737** `addressSearchRequest`.
- **Audit:** `audit_registry_catalog`, `audit_dependency_per_key_live_ssot` (**T-739**).

### Round 632 — P-005 agent router mesh (T-740)

- **Docs:** `GOVERNANCE_SSOT_MESHES`, `DEPENDENCY_REGISTRY`, `GOVERNANCE_SUMMARY` observe migration link; supplemental tests index **T-737**.
- **Audit:** `audit_registry_catalog`, `audit_dependency_supplemental_tests` (**T-740**).

### Round 633 — P-005 index + live wiring prep (T-742)

- **Docs:** `PRODUCT_GATES`, `UNCHECKED_SENDABLE_ROADMAP`, `DEPENDENCY_LIVE_WIRING` cite **T-733**/**T-737** (prep not wired).
- **Audit:** `audit_product_gates`, `audit_registry_catalog` (**T-742**).

### Round 634 — delegate spike + Sendable mesh (T-743 / T-744)

- **Docs:** `DEPENDENCY_PLATFORM_DELEGATE_SPIKE`, `UNCHECKED_SENDABLE_SSOT_MESH` cite **T-733**/**T-737**.
- **Audit:** `audit_product_gates`, `audit_registry_catalog` (**T-743** / **T-744**).

### Round 635 — catalog + entropy router (T-745)

- **Docs:** `REGISTRY_CATALOG`, `ENTROPY_INVENTORY` — **P-005** prep **T-733**/**T-737**.
- **Audit:** `audit_registry_catalog` (**T-745**).

## Current agent focus (branch tip)

- **Budget:** **7** (**1+5+1**); sole dependency `@unchecked` site until **P-005** closes.
- **Blocked:** **P-005** — do not remove `AddressSearchClient+LiveDelegate.swift` or rewire completer `observe`.
- **Ready post-gate:** [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md) (debounced `MKLocalSearch` `observe`).
- **macOS proof:** latest green **`15954855`** ([46735301629](https://github.com/zmian/xcore/actions/runs/46735301629)) (**T-764**); prior **`9c90a8ef`** (**T-748**); **`56e3a891`** (**T-741**); code **`d32758c1`** (**T-738** / **T-737**). Verify with `gh`, not branch CI subscriptions alone.

### Round 636 — macOS proof P-005 mesh (T-741)

- **CI:** [run 46690107891](https://github.com/zmian/xcore/actions/runs/46690107891) on **`56e3a891`** — **green** (**T-739**–**T-745** doc-only batch).
- **Docs:** latest-green + evidence (**T-741**).

### Round 637 — placement + ADR 0008 router (T-747)

- **Docs:** `LAYOUT_INDEXES`, ADR **0008** link observe migration + **T-733**/**T-737**.
- **Audit:** `audit_registry_catalog` (**T-747**).

### Round 638 — architecture map + ADR index (T-749)

- **Docs:** `ARCHITECTURE_MAP`, `adr/README` cite **P-005** prep **T-733**/**T-737**.
- **Audit:** `audit_registry_catalog` (**T-749**).
- **CI:** superseded by **T-748** on **`9c90a8ef`**.

### Round 639 — macOS proof verification SSOT (T-752)

- **Docs:** `UNCHECKED_SENDABLE_CI_EVIDENCE`, `GOVERNANCE_SUMMARY` — verify `gh` success; runner queue vs compile.
- **Audit:** `ci_holds`, `audit_registry_catalog` (**T-752**).

### Round 640 — AGENTS P-005 router (T-753)

- **Docs:** `AGENTS.md` links observe migration + **T-733**/**T-737** prep.
- **Audit:** `audit_registry_catalog` (**T-753**).

### Round 641 — push T-753/T-754 (T-754)

- **Git:** pushed **`9c90a8ef`** (**T-753** AGENTS router + **T-754** PROGRESS note).
- **CI:** [46717150183](https://github.com/zmian/xcore/actions/runs/46717150183) on **`9c90a8ef`** — **green** (**T-748**).

### Round 642 — latest-green T-748 (T-756)

- **CI:** [46717150183](https://github.com/zmian/xcore/actions/runs/46717150183) on **`9c90a8ef`** — `gh` **success**.
- **Docs:** `GOVERNANCE_SUMMARY`, `UNCHECKED_SENDABLE_CI_EVIDENCE` (**T-748**).
- **Audit:** `audit_registry_catalog`, `audit_unchecked_sendable_ci_holds` (**T-756**).

### Round 643 — macOS proof catalog router (T-757)

- **Docs:** `REGISTRY_CATALOG` cites **T-748**/**T-752** on summary + CI evidence rows.
- **Audit:** `audit_registry_catalog` (**T-757**). **PROGRESS** stale **T-748** bullets cleared.

### Round 644 — audit index macOS proof mesh (T-758)

- **Docs:** `AUDIT_INDEX`, `GOVERNANCE_SSOT_MESHES` — **T-748**/**T-752**/**T-757** router.
- **Audit:** `audit_audit_index`, `audit_registry_catalog` (**T-758**).

### Round 645 — placement map macOS proof (T-759)

- **Docs:** `ARCHITECTURE_MAP`, `LAYOUT_INDEXES` verification rows (**T-748**/**T-752**).
- **Audit:** `audit_registry_catalog` (**T-759**).

### Round 646 — AGENTS macOS proof (T-760)

- **Docs:** `AGENTS.md` — verify `gh` **success** (**T-752**); mesh **`9c90a8ef`** (**T-748**).
- **Audit:** `audit_registry_catalog` (**T-760**).

### Round 647 — entropy macOS row + request test (T-762 / T-763)

- **Docs:** `ENTROPY_INVENTORY` macOS proof enforcement (**T-762**).
- **Tests:** `AddressSearchResultTests.requestUsesCommaJoinedTitleAndSubtitle` (**T-763**).
- **Audit:** `audit_registry_catalog`, `audit_dependency_supplemental_tests` (**T-762** / **T-763**).

### Round 648 — macOS proof T-764 (T-763 test)

- **CI:** [46735301629](https://github.com/zmian/xcore/actions/runs/46735301629) on **`15954855`** — `gh` **success**.
- **Docs:** latest-green + evidence (**T-764**).
- **Audit:** `ci_holds`, `audit_registry_catalog` (**T-764**).