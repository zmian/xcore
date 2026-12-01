# CI test policy

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Hosted macOS CI (`make test` with `-DCI`) must not run integration tests that depend on live geocoding, external HTTP/WebKit redirects, or simulator timing.

## Summary

| Mechanism | Count | Notes |
| --- | ---: | --- |
| `#if !CI` compile exclusion | 1 suite | `LiveAddressSearchClientTests` (5 methods) |
| `@Test(.disabled(if: TestEnvironment.isCI))` | 5 | See table below |
| `@Suite(.serialized)` | 7 | Global/shared state under parallel `make test` |

**Compile-excluded suites: 1** (`audit_ci_test_policy.sh`). **Runtime CI skips: 5** (same audit). **Serialized suites: 7** (same audit).

## Compile exclusion (`#if !CI`)

| File | Reason |
| --- | --- |
| `Tests/XcoreTests/Clients/LiveAddressSearchClientTests.swift` | Live `AddressSearchClient` geocoding |

## Global Theme SSOT (parallel tests)

`Theme.defaultSpacing` and `Theme.interItemHSpacing` are process-wide SSOT values. Under parallel `make test`, another test can mutate them before `ThemeLayoutTests` runs.

**Canonical reset:** `resetThemeSpacingSSOTForParallelTesting()` in `ThemeLayoutTests.swift` (`Theme.defaultSpacing = .s5`, `Theme.interItemHSpacing = .s3`, aligned with [SPACING_SCALE.md](./SPACING_SCALE.md)). The suite uses `@Suite(.serialized)` because tests mutate global `Theme` spacing. **Spacing assertions** in `ThemeLayoutTests` use `CGFloat.s*` tokens only (no bare point literals in assignments or `#expect`; T-161–T-163). Enforced by `audit_theme_test_isolation.sh` and cross-checked by `audit_ci_test_policy.sh`.

| File | Tests calling reset |
| --- | --- |
| `Tests/XcoreTests/Components/ThemeLayoutTests.swift` (`@Suite(.serialized)`, T-153) | All tests call `resetThemeSpacingSSOTForParallelTesting()` before spacing assertions (T-135) |

## Serialized test suites

Parallel `make test` can interleave mutations of process-wide state. Suites that touch globals or shared storage use `@Suite(.serialized)` (precedent: T-057 `DependencyKeyDefaultsTests` pattern for UIKit pasteboard).

| File | Reason |
| --- | --- |
| `Tests/XcoreTests/Components/ThemeLayoutTests.swift` | Global `Theme` spacing SSOT (T-153) |
| `Tests/XcoreTests/DateTests.swift` | `Calendar.default` in suite `init` |
| `Tests/XcoreTests/Clients/PasteboardClientTests.swift` | Pasteboard / simulator stability (T-058) |
| `Tests/XcoreTests/PondTests.swift` | Shared `Pond` / Keychain fixtures |
| `Tests/XcoreTests/Clients/SessionCounterPondStorageTests.swift` | `FeatureFlag.setValue` for `reviewPromptVisitMultipleOf` (**T-523**) |
| `Tests/XcoreTests/MainActorTests.swift` | `MainActor.runImmediately` + `UIScreen` from mixed queues under parallel Swift Testing (**T-551**) |
| `Tests/XcoreTests/Clients/PushNotificationsClientTests.swift` | `.live` / `UNUserNotificationCenter`; host path flake under parallel clones (**T-698**) |

## Runtime skips

| File | Test | Reason |
| --- | --- | --- |
| `Tests/XcoreTests/URLTests.swift` | `resolvingRedirectedLink` | External redirect / WebKit |
| `Tests/XcoreTests/DateTests.swift` | `formatted_relative_until_era` | Runner date/locale formatting |
| `Tests/XcoreTests/DateTests.swift` | `formatted_relative_until_month` | Runner date/locale formatting |
| `Tests/XcoreTests/Clients/AppPhaseOperationTests.swift` | `operationExecutesAfterDelay` | Simulator timing |
| `Tests/XcoreTests/Clients/AppPhaseOperationTests.swift` | `operationCancelledBeforeExecution` | Simulator timing |

## Workflow guards

- `Makefile`: per-test execution allowance (5 minutes) when `CI` is set; `make test` uses unfiltered `xcodebuild` output on CI; **`-maximum-concurrent-test-simulator-destinations 1`** (**T-552**); **`-parallel-testing-enabled YES -maximum-parallel-testing-workers 1`** (**T-554**) — one simulator xctest runner (avoids multi-clone 0s mass-fail, T-553) without full serial runs that hang stream suites (T-054).
- `.github/workflows/ci.yml`: job timeout 60 minutes; Test step timeout 45 minutes.
- **Install tools:** `brew install ripgrep swiftlint swiftformat` (audits require `rg` on the runner).
- **Architecture audit shell:** GitHub-hosted macOS uses **Bash 3.2** (`/bin/bash`). Audit scripts must not use `mapfile`, `declare -A`, or `head -n -` (see T-060, T-061, T-129). Enforced by `audit_ci_test_policy.sh`.

## Swift Testing + `swift-dependencies`

XCTest installs `testValue` automatically; **Swift Testing does not**. Regression pattern (`DependencyKeyDefaultsTests`):

1. Wrap the body in `withDependencies { $0 = .test }`.
2. Wrap calls that hit production `testValue` (`.unimplemented`) in `withExpectedIssue { … }`.
3. Avoid touching `UIPasteboard.general` in default tests (use `PasteboardClientTests` for live vs noop); simulators can hang under parallel testing.

Related: T-050, T-051, T-056–T-058 in `TASK_POOL.md`.