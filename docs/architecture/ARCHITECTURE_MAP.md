# Xcore architecture map

Placement router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md).

## Packaging

```mermaid
flowchart TB
  subgraph consumers [App targets]
    App[Example app / host apps]
  end
  subgraph xcore_pkg [Swift package Xcore]
    Target[Xcore target]
    Res[Resources / Localizable.strings]
  end
  subgraph deps [Third-party]
    SDW[SDWebImage]
    AC[AnyCodable]
    KC[KeychainAccess]
    DEP[swift-dependencies]
  end
  App --> Target
  Target --> SDW
  Target --> AC
  Target --> KC
  Target --> DEP
  Target --> Res
```

## Source layout (logical, not SPM targets)

| Layer | Directory | Depends on | Notes |
| --- | --- | --- | --- |
| Foundation helpers | `Swift/Extensions`, `Swift/Helpers`, `Swift/Protocols`, `Swift/PropertyWrappers` | Foundation, re-exported deps | [FOUNDATION_INDEXES.md](./FOUNDATION_INDEXES.md) · [EXTENSION_INDEXES.md](./EXTENSION_INDEXES.md) · [EXTENSION_SSOT_MESHES.md](./EXTENSION_SSOT_MESHES.md) |
| Components | `Swift/Components/*` | Helpers | [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md) · [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) · [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md) · [COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md) · [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) (**T-349–T-354**) |
| DI clients | `Swift/Dependencies/*` | Components + Cocoa/SwiftUI as needed | [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) § layout + § Composite registration (**T-366**); [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) (ADR 0002); [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) (`+Live` / `+LiveDelegate` **T-597**–**T-603**); [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md) (**T-513**–**T-528**, **T-521**–**T-523** session/review Pond enforcement; **T-578** delegate § **T-422**); [SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md) (**T-521**); [REQUEST_REVIEW_CLIENT.md](./REQUEST_REVIEW_CLIENT.md) (**T-522**); [DEPENDENCY_SUPPLEMENTAL_TESTS.md](./DEPENDENCY_SUPPLEMENTAL_TESTS.md); [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) (**1** `@unchecked` site — **T-422** / **T-717**; package buckets **T-439** **1+5+1**); [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md) (**T-579**); [ROOT_DEPENDENCY_CLIENTS.md](./ROOT_DEPENDENCY_CLIENTS.md); [HOST_WIRED_DEPENDENCY_CLIENTS.md](./HOST_WIRED_DEPENDENCY_CLIENTS.md); [POND_STORAGE.md](./POND_STORAGE.md); tests [DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md) |
| UIKit | `Cocoa/*` | Swift components | [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md) · [COCOA_COMPONENT_INDEX.md](./COCOA_COMPONENT_INDEX.md), [COCOA_EXTENSIONS_INDEX.md](./COCOA_EXTENSIONS_INDEX.md), [COCOA_SUPPORTING_INDEX.md](./COCOA_SUPPORTING_INDEX.md) |
| SwiftUI | `SwiftUI/*` | Swift + Cocoa | [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md) · [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) (+ [SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md](./SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md)), [SWIFTUI_EXTENSIONS_INDEX.md](./SWIFTUI_EXTENSIONS_INDEX.md) · [EXTENSION_SSOT_MESHES.md](./EXTENSION_SSOT_MESHES.md) |

**Dependency direction:** SwiftUI → Cocoa/UIKit → Swift components → Helpers. Cocoa→SwiftUI import allowlist: [LAYER_IMPORTS.md](./LAYER_IMPORTS.md).

### Module boundary conventions (T-013 baseline)

| Belongs in | Examples | Avoid |
| --- | --- | --- |
| `Swift/Dependencies/` | `OpenURLClient`, `AppPhaseClient`, service structs | Heavy SwiftUI view code |
| `Swift/Components/` | `FeatureFlag`, `Analytics`, `Cache` | Direct `UIApplication` calls without Cocoa layer |
| `SwiftUI/Components/` | `Pond`, `DataStatusView` | Presentation only — [DATA_STATUS_COMPONENT.md](./DATA_STATUS_COMPONENT.md); no duplicate state machines |
| `Cocoa/Components/` | `ImageFetcher`, `HUD` | SwiftUI-only types |

`Pond` remains under SwiftUI because storage keys tie to SwiftUI previews and environment; dependency key is still audited like other clients.

### Placement SSOT (components + extensions)

| Layer | Components | Extensions |
| --- | --- | --- |
| Swift | 14 domains + 18 root — [SWIFT_COMPONENT_ROOT_PRIMITIVES.md](./SWIFT_COMPONENT_ROOT_PRIMITIVES.md) | 4 folders + 24 root — [SWIFT_EXTENSIONS_SSOT_MESH.md](./SWIFT_EXTENSIONS_SSOT_MESH.md) |
| SwiftUI | 21 domains + 12 root — [SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md](./SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md) | 2 folders + 35 root `View+` — [SWIFTUI_EXTENSIONS_SSOT_MESH.md](./SWIFTUI_EXTENSIONS_SSOT_MESH.md) |
| Cocoa | 3 domains + 7 root — [COCOA_COMPONENT_ROOT_PRIMITIVES.md](./COCOA_COMPONENT_ROOT_PRIMITIVES.md) | `UIFont/` + 23 root — [COCOA_EXTENSIONS_SSOT_MESH.md](./COCOA_EXTENSIONS_SSOT_MESH.md) |

Hub: [EXTENSION_SSOT_MESHES.md](./EXTENSION_SSOT_MESHES.md). Component roots: [COMPONENT_ROOT_PRIMITIVES_INDEX.md](./COMPONENT_ROOT_PRIMITIVES_INDEX.md). Mesh index: [GOVERNANCE_SSOT_MESHES.md](./GOVERNANCE_SSOT_MESHES.md).

## State ownership

| Concern | Owner | Location |
| --- | --- | --- |
| Feature flag provider stack | `FeatureFlag.provider` (static composite) | `FeatureFlag+Providers.swift` |
| Analytics provider list | `Analytics.providers` (instance) | `Analytics.swift` |
| Image fetcher registration | `UIImage` namespace / composite | `ImageFetcher/*` |
| Dependency defaults | `DependencyKey` live/test/preview | `*/Dependencies/*` |
| Localized copy | Generated `LocalizableStrings` | SwiftGen + `Resources/` |
| Typed metadata bags | `UserInfoContainer` | `UserInfoKey.swift` (ADR 0005) |
| Layout / theme defaults | `Theme.default` (spacing via `s5`/`s3` at init); frozen scale on `CGFloat`; forwarders in `AppConstants` | [THEME_COMPONENT.md](./THEME_COMPONENT.md), `SPACING_SCALE.md` (ADR 0005; `audit_layout_ssot.sh`, `audit_spacing_scale.sh`, `audit_theme_test_isolation.sh`) |
| Analytics provider hub | `Analytics` init `uniqued(\.id)` (T-349) | [ANALYTICS_COMPONENT.md](./ANALYTICS_COMPONENT.md) · [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) |
| CI test isolation | 5 runtime skips, `#if !CI` suites, `@Suite(.serialized)` catalog | `TEST_CI_POLICY.md` (`audit_ci_test_policy.sh`, `audit_governance_metrics.sh`) |
| `@unchecked Sendable` (7) | Layer mesh (**T-439** **1+5+1**); **T-717** P-004; **T-607** pivot; **E-011** **T-627**; **E-002b** **T-643**; **E-009** **T-658**; **T-660**; `+LiveDelegate` **T-597–T-606**; **`+LiveEngine`** **T-611**–**T-614** | [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md) · [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) · [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md) (`audit_unchecked_sendable_ci_holds.sh`) |
| Product gates (P-002, P-003) | Index + per-gate SSOT | [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-446**; pending gate doc mesh **T-587–T-588** **T-589**); ADR 0008 (`audit_product_gates.sh`) |

## Duplicate / parallel implementations

| Semantics | Implementations | Verdict |
| --- | --- | --- |
| Unique elements by key | `Collection.uniqued`, `uniqued(_:)` | **Canonical** — single helper |
| Composite provider registration | Analytics, FeatureFlagProvider, ImageFetcher | **Shared dedupe SSOT** — ADR 0004 [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) · `audit_composite_registration.sh` (**T-349–T-354**) |
| Lifecycle event hub | `EventsClient` / `AppPhaseClient` | **Canonical** — ADR 0002 [EVENTS_CLIENT.md](./EVENTS_CLIENT.md); not ADR 0004 composite (**T-381**) |
| Address search | Struct `AddressSearchClient` + `LiveAddressSearchClient` engine; completer delegate until **P-005** — [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md) (**T-686**; prep **T-733**/**T-737**) | **Canonical** (T-107); delegate removal gated |
| Top view controller | `UIApplication.topViewController` + `UIWindow.topViewController` | **Layered** — window delegates to application helper |

## Verification entrypoints

| Command | Purpose |
| --- | --- |
| `make build` | Compile Example + Xcore |
| `make test` | Full test suite |
| `make lint` | SwiftLint |
| `make audit-architecture` | Governance audits — [AUDIT_INDEX.md](./AUDIT_INDEX.md), [GOVERNANCE_METRICS.md](./GOVERNANCE_METRICS.md), [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md) (no Xcode) |
| macOS CI proof (after code change) | Latest green **`9c90a8ef`** (**T-748**); record only when `gh` shows **`conclusion: success`** (**T-752**) | [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md) · [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) · [REGISTRY_CATALOG.md](./REGISTRY_CATALOG.md) (**T-757**) |