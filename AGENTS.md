# AGENTS

This repo targets the latest iOS, Xcode, and Swift releases plus an example app.

## Verification

Run verification from the repo root through the Makefile. Do not use `swift test`
or ad-hoc `xcodebuild`.

- `make build` — compile the `Example` scheme in `Xcore.xcworkspace`.
- `make test` — run the full suite through the `Example` scheme.
- `make test TEST_ONLY=XcoreTests/SomeTests/someTest` — run one relevant test.
- `make run` — build, install, and launch the example app.
- `make build-docc` — generate DocC static site output under `.build/docc`.
- `make lint` / `make format-check` — SwiftLint / SwiftFormat checks.
- `make format` — apply SwiftFormat.
- `make clean` — reset derived data and repo-local build state.

Rules:

- Use `make build` for compile errors, warnings, and API-shape changes.
- Use `make test TEST_ONLY=...` only for tests directly tied to the change.
- Do not use unrelated tests as a proxy.
- Do not run multiple `make` / `xcodebuild` jobs in the same checkout.
- If verification fails strangely after interruption or concurrency, run
  `make clean` and retry.
- If Xcode is unavailable, say so and list the exact `make` commands to run.

The Makefile sets `DEVELOPER_DIR` to `/Applications/Xcode.app/Contents/Developer`
and uses `Xcore.xcworkspace` + the `Example` scheme. That is the supported path.

## Code Standards

- Use the latest iOS, Xcode, Swift, and SwiftUI APIs.
- Do not add backwards-compatibility shims, `@available` fallbacks, or legacy API
  workarounds unless explicitly requested.
- Keep fixes direct. Add abstraction only when it removes real complexity.
- Public API changes need docs matching nearby public API docs.
- Breaking API or behavior changes are allowed when they improve correctness or
  modernity. Do not preserve legacy behavior by default.
- For SwiftUI and concurrency warnings, follow the framework API contract; do not
  add unsafe workarounds.

## Architecture governance

Ongoing entropy reduction is tracked under `docs/architecture/` — start with
`docs/architecture/GOVERNANCE_SUMMARY.md`, `docs/architecture/REGISTRY_CATALOG.md`, and
`docs/architecture/LAYOUT_INDEXES.md` (where to put new source files).
Layout hubs: `COMPONENT_INDEXES.md`, `EXTENSION_INDEXES.md`, `FOUNDATION_INDEXES.md`. Component domain map: `COMPONENT_DOMAIN_SSOT_MESH.md`. Extension meshes: `EXTENSION_SSOT_MESHES.md`. Mesh index: `GOVERNANCE_SSOT_MESHES.md`.
Registries: `DEPENDENCY_REGISTRY.md` (14 `@Dependency` keys).
Before adding a `@Dependency` client, read `docs/architecture/adr/0002-dependency-client-template.md`,
then place it per `docs/architecture/DEPENDENCY_LAYOUT.md` (subfolder `*+Live.swift`, root inline `live`,
or host-wired `liveValue: .unimplemented` — see live wiring table in `DEPENDENCY_REGISTRY.md`;
E-007 sync engines in sibling `*+LiveEngine.swift` (**T-611**–**T-612**; `audit_dependency_layout.sh`);
platform `NSObject` delegates in sibling `*+LiveDelegate.swift` (**T-597**–**T-603**);
`DEPENDENCY_LIVE_WIRING.md` for sync `LockIsolated` holders vs async direct capture (E-007 / E-012;
`audit_unchecked_sendable_ci_holds.sh`); `audit_dependency_layout.sh`). Event hub: `docs/architecture/EVENTS_CLIENT.md` (ADR 0002; not ADR 0004 provider lists — `COMPOSITE_REGISTRATION.md`). Root inline clients:
`docs/architecture/ROOT_DEPENDENCY_CLIENTS.md`. Host-wired: `docs/architecture/HOST_WIRED_DEPENDENCY_CLIENTS.md`.
Dependency test map: `docs/architecture/DEPENDENCY_CLIENT_TESTS.md` (`audit_dependency_client_tests.sh`).
Supplemental tests: `docs/architecture/DEPENDENCY_SUPPLEMENTAL_TESTS.md`. Variant split: `docs/architecture/VARIANT_SPLIT_CLIENTS.md`.
Registration composites (FeatureFlag, ImageFetcher, Analytics): `docs/architecture/COMPOSITE_REGISTRATION.md` (`adr/0004-composite-registration.md`; `audit_composite_registration.sh`; layer mesh `COMPOSITE_SSOT_MESH.md`).
Pond: `docs/architecture/POND_STORAGE.md`. Address search: `docs/architecture/ADDRESS_SEARCH_CLIENT.md` · **P-005** observe migration: `docs/architecture/ADDRESS_SEARCH_OBSERVE_MIGRATION.md` (**T-733**/**T-737** prep). Push notifications: `docs/architecture/PUSH_NOTIFICATIONS_CLIENT.md`. Audio player: `docs/architecture/AUDIO_PLAYER_CLIENT.md`. Session counter: `docs/architecture/SESSION_COUNTER_CLIENT.md` (Pond: `SESSION_COUNTER_POND_STORAGE.md`). Request review: `docs/architecture/REQUEST_REVIEW_CLIENT.md`. Haptic feedback: `docs/architecture/HAPTIC_FEEDBACK_CLIENT.md`.
Concurrency: **3** allowlisted `nonisolated(unsafe)` colocated cache statics only (**T-658**); no other `nonisolated(unsafe)` in `Sources/Xcore`; associated keys use `AssociatedObjectKey` (`adr/0006-concurrency-and-associated-keys.md`). **`@unchecked Sendable` budget 7** (**T-439** **1+5+1**; **E-009** **T-658** / E-009e; **T-660** delegate removal): update `UNCHECKED_SENDABLE_INVENTORY.md` and `GOVERNANCE_METRICS.md` (`adr/0007-unchecked-sendable-inventory.md`). Mesh: `UNCHECKED_SENDABLE_SSOT_MESH.md`. Dependency keys: `DEPENDENCY_UNCHECKED_SENDABLE.md` (`audit_dependency_unchecked_sendable_sites.sh`, **T-422**). Subfolder `+Live` router: `docs/architecture/DEPENDENCY_PER_KEY_LIVE_SSOT.md` — `@unchecked` delegate rows **T-578**–**T-580** (per-key CLIENT § **T-422**; do not reopen doc mesh without audits). Primitives: `SENDABLE_PRIMITIVES.md` (`audit_sendable_primitives_sites.sh`, **T-425**). Do not re-apply macOS-failed reductions listed in `UNCHECKED_SENDABLE_CI_EVIDENCE.md` (`adr/0009-unchecked-sendable-ci-holds.md`). E-011 closed T-627 (`LiveAudioClient` plain `Sendable`); do not re-open T-254 patterns — [AUDIO_PLAYER_CLIENT.md](docs/architecture/AUDIO_PLAYER_CLIENT.md). Platform `NSObject` delegates: `adr/0010-platform-live-delegates.md` (`+LiveDelegate` file; **T-597**–**T-603**). E-007 `+LiveEngine`: `DEPENDENCY_LAYOUT.md` (**T-611**–**T-619**). Pond Codable read/write: `adr/0011-pond-codable-storage.md` (`Pond+CodableStorage.swift`). Product gates blocking Sendable reductions: `docs/architecture/PRODUCT_GATES.md` (**T-446**; pending gate doc mesh **T-587–T-588** **T-589**; `adr/0008-product-gates-index.md`).
Layout spacing: `SPACING_SCALE.md` (`Theme.init` defaults `.s5`/`.s3`; parallel CI resets in `TEST_CI_POLICY.md`; `adr/0005-metadata-and-theme-globals.md`).
CI tests: `TEST_CI_POLICY.md` (5 runtime skips incl. Date relative formatting, `#if !CI` live suites, `@Suite(.serialized)` catalog; headline counts in `GOVERNANCE_METRICS.md`).

Verification without Xcode: `make audit-architecture` (**44** checks; see
`docs/architecture/AUDIT_INDEX.md`). macOS CI needs Homebrew `ripgrep`; audit shell scripts
target Bash 3.2 (no `mapfile` / `declare -A`). After behavioral pushes, record latest-green only when
`gh` shows check-run **`conclusion: success`** (**T-752**) — not branch CI subscriptions alone; update
`docs/architecture/UNCHECKED_SENDABLE_CI_EVIDENCE.md` and `GOVERNANCE_SUMMARY.md` (latest green **`15954855`**, **T-764**).

## Fixed Decisions

- Xcore is one Swift package target: `import Xcore`. Folders (`Swift/`,
  `SwiftUI/`, `Cocoa/`) are organization only. Do not propose submodule splits
  unless asked or backed by measured build-time pain.
- Keep `zmian/AnyCodable` on `master`. Do not pin it, replace it with an in-repo
  type, remove `@_exported import AnyCodable`, or rework `CodingFormatStyle`
  unless a built-in Swift/Foundation feature is clearly better than the current
  AnyCodable implementation.
