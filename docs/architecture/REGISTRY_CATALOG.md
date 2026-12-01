# Governance catalog (agent SSOT)

Single entry point for architecture artifacts on [PR #153](https://github.com/zmian/xcore/pull/153).

**Where to put new code:** [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md) → [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md) · [EXTENSION_INDEXES.md](./EXTENSION_INDEXES.md) · [FOUNDATION_INDEXES.md](./FOUNDATION_INDEXES.md).

**Events vs composites (ADR 0002 vs 0004):** lifecycle pub/sub → [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) · [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) § Composite registration (**T-366**). Provider/fetcher id dedupe → [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) (**T-349–T-354**). Cross-doc enforcement mesh **T-366–T-391** (`audit_registry_catalog.sh`, `audit_composite_registration.sh`, `audit_dependency_client_shapes.sh`).

## Registries (counts enforced in CI)

| Doc | What |
| --- | --- |
| [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md) | Agent router: component / extension / foundation / dependency placement |
| [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) | 14 production keys + live wiring; § composite vs DI boundary (**T-366**); not ADR 0004 lists |
| [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md) | Folder layout; `+Live` / `+LiveEngine` / `+LiveDelegate` / root inline / host-wired (`audit_dependency_layout.sh`, **T-603**, **T-611**–**T-612**) |
| [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md) | Sync holders + `+LiveEngine` (**T-611**–**T-612**); async capture; platform `+LiveDelegate` (**T-597**–**T-603**; E-007 / E-012) |
| [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) | `@unchecked` map for registry keys; **1** site inventory (**T-627**; `audit_dependency_unchecked_sendable_sites.sh`, **T-422**); per-key mesh **T-578**–**T-581** |
| [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) | Ranked **7→6** levers; **E-014** guardrails (**T-669**); **P-004** closed **T-717**; **P-005** rank **1** prep **T-733**/**T-737** |
| [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md) | **P-004** host delegate migration sketch (**T-685**) |
| [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md) | **P-005** completer removal sketch (**T-686**; code prep **T-733**/**T-737**; not wired) |
| [ROOT_DEPENDENCY_CLIENTS.md](./ROOT_DEPENDENCY_CLIENTS.md) | Four root inline `live` clients; `OpenURLClient.live` naming (T-176) |
| [HOST_WIRED_DEPENDENCY_CLIENTS.md](./HOST_WIRED_DEPENDENCY_CLIENTS.md) | `appMonitoring` / `appStatus`; package `liveValue: .unimplemented` (T-177) |
| [VARIANT_SPLIT_CLIENTS.md](./VARIANT_SPLIT_CLIENTS.md) | `PushNotificationsClient` `+Noop` / `+Unimplemented` split (T-185) |
| [LEGACY_DEPENDENCY_FOLDER_SUFFIX.md](./LEGACY_DEPENDENCY_FOLDER_SUFFIX.md) | Two allowed `*Client` subfolder names (T-189) |
| [SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md) | Pond storage helper pattern (`sessionCounter`, T-170) |
| [POND_STORAGE.md](./POND_STORAGE.md) | `pond` placement, Codable SSOT (ADR 0011), variant contract (T-334–T-346) |
| [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) | Feature flag / image fetcher / analytics id dedupe (ADR 0004; **T-349–T-354**) |
| [COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md) | Composite → layer SSOT map; init-dedupe tests (T-312, T-352; Analytics T-349) |
| [FEATURE_FLAG_COMPONENT.md](./FEATURE_FLAG_COMPONENT.md) | Static `FeatureFlag` composite (T-310) |
| [UIImage_COMPONENT.md](./UIImage_COMPONENT.md) | Cocoa fetcher/transform composites (T-311) |
| [DEPENDENCY_SUPPLEMENTAL_TESTS.md](./DEPENDENCY_SUPPLEMENTAL_TESTS.md) | Template / live / defaults tests outside registry rows |
| [DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md) | 14 keys → test paths; zero Backlog/Exempt (`audit_dependency_client_tests.sh`) |
| [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) | `EventsClient` template (ADR 0002); `AppPhaseClient`; not ADR 0004 composite (**T-379**) |
| [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) | Address search struct client; **P-005** / ADR **0014** (**T-676**); prep **T-733**/**T-737** |
| [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) | Push live + routing SSOT; **P-004** / ADR **0013** (**T-672**) |
| [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md) | Audio sync holder + `+LiveEngine` (**T-611**); **E-011** queue (**T-608**); **closed T-627** |
| [SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md) | Session counter E-007 + `+LiveEngine` (**T-612**); Sendable struct (T-281) |
| [STATELESS_LIVE_DEPENDENCY_CLIENTS.md](./STATELESS_LIVE_DEPENDENCY_CLIENTS.md) | Stateless `+Live` pattern hub E-013 (T-282) |
| [HAPTIC_FEEDBACK_CLIENT.md](./HAPTIC_FEEDBACK_CLIENT.md) | Haptic engines + impact `FeedbackStyle` wiring (T-511) |
| [REQUEST_REVIEW_CLIENT.md](./REQUEST_REVIEW_CLIENT.md) | Request review live enable gate + session visit gating split (T-506) |
| [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md) | Index of six subfolder `+Live` per-key docs (**T-513**); `@unchecked` delegate rows **T-422** / **T-578** |
| [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) | App phase client test defaults (P-003) |
| [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) | Legacy `Date.LegacyFormatStyle` gate (P-002) |
| [EXTENSION_INDEXES.md](./EXTENSION_INDEXES.md) | Hub: Swift / SwiftUI / Cocoa extension indexes |
| [EXTENSIONS_INDEX.md](./EXTENSIONS_INDEX.md) | Swift/Extensions folders and root files |
| [COCOA_EXTENSIONS_INDEX.md](./COCOA_EXTENSIONS_INDEX.md) | Cocoa/Extensions layout |
| [COCOA_SUPPORTING_INDEX.md](./COCOA_SUPPORTING_INDEX.md) | Cocoa/Blocks and Protocols |
| [SWIFTUI_EXTENSIONS_INDEX.md](./SWIFTUI_EXTENSIONS_INDEX.md) | SwiftUI/Extensions layout |
| [SWIFTUI_EXTENSIONS_SSOT_MESH.md](./SWIFTUI_EXTENSIONS_SSOT_MESH.md) | Gesture/Size + View+ routing (T-327) |
| [SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md](./SWIFTUI_COMPONENT_ROOT_PRIMITIVES.md) | SwiftUI/Components root views (T-326) |
| [SWIFT_COMPONENT_ROOT_PRIMITIVES.md](./SWIFT_COMPONENT_ROOT_PRIMITIVES.md) | Swift/Components root types (T-331) |
| [COCOA_COMPONENT_ROOT_PRIMITIVES.md](./COCOA_COMPONENT_ROOT_PRIMITIVES.md) | Cocoa/Components root UIKit (T-331) |
| [COMPONENT_ROOT_PRIMITIVES_INDEX.md](./COMPONENT_ROOT_PRIMITIVES_INDEX.md) | Hub: 37 root component files (T-332) |
| [FATAL_ERROR_HELPERS.md](./FATAL_ERROR_HELPERS.md) | FatalReason / Pond debug traps (T-333) |
| [SWIFTUI_VIEW_EXTENSIONS_ROUTING.md](./SWIFTUI_VIEW_EXTENSIONS_ROUTING.md) | 35 root extension files (T-327) |
| [EXTENSION_SSOT_MESHES.md](./EXTENSION_SSOT_MESHES.md) | Extension mesh hub (T-328–T-329) |
| [SWIFT_EXTENSIONS_SSOT_MESH.md](./SWIFT_EXTENSIONS_SSOT_MESH.md) | Swift/Extensions (T-329) |
| [COCOA_EXTENSIONS_SSOT_MESH.md](./COCOA_EXTENSIONS_SSOT_MESH.md) | Cocoa/Extensions (T-328) |
| [SWIFT_ROOT_EXTENSIONS_ROUTING.md](./SWIFT_ROOT_EXTENSIONS_ROUTING.md) | 24 Swift root extensions (T-329) |
| [COCOA_UIKIT_EXTENSIONS_ROUTING.md](./COCOA_UIKIT_EXTENSIONS_ROUTING.md) | 23 Cocoa root extensions (T-328) |
| [FOUNDATION_INDEXES.md](./FOUNDATION_INDEXES.md) | Hub: Helpers / Protocols / PropertyWrappers |
| [HELPERS_INDEX.md](./HELPERS_INDEX.md) | 9 `Swift/Helpers` files |
| [SWIFT_PROTOCOLS_INDEX.md](./SWIFT_PROTOCOLS_INDEX.md) | 4 `Swift/Protocols` files |
| [SWIFT_PROPERTY_WRAPPERS_INDEX.md](./SWIFT_PROPERTY_WRAPPERS_INDEX.md) | 6 `Swift/PropertyWrappers` files |
| [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md) | Hub: Swift / SwiftUI / Cocoa component domain indexes |
| [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md) | Domain folder → deep SSOT map (T-313) |
| [DATA_STATUS_COMPONENT.md](./DATA_STATUS_COMPONENT.md) | Swift model + SwiftUI view (T-314) |
| [MONEY_COMPONENT.md](./MONEY_COMPONENT.md) | Money appearance + formatting (T-316) |
| [APP_ERROR_COMPONENT.md](./APP_ERROR_COMPONENT.md) | App error hub (T-317) |
| [ASSETS_COMPONENT.md](./ASSETS_COMPONENT.md) | System asset identifiers (T-318) |
| [CONCURRENCY_COMPONENT.md](./CONCURRENCY_COMPONENT.md) | Async stream helpers (T-318) |
| [CONFIGURATION_COMPONENT.md](./CONFIGURATION_COMPONENT.md) | `Appliable` pattern (T-318) |
| [ENCODING_COMPONENT.md](./ENCODING_COMPONENT.md) | Hex / Base64 / crypto (T-318) |
| [TRANSFORMER_COMPONENT.md](./TRANSFORMER_COMPONENT.md) | Sync + async transformers (T-318) |
| [HUD_COMPONENT.md](./HUD_COMPONENT.md) | Cocoa HUD + SwiftUI hosting (T-319) |
| [SWIZZLE_COMPONENT.md](./SWIZZLE_COMPONENT.md) | `SwizzleManager` launch contract (T-319) |
| [ENVIRONMENT_COMPONENT.md](./ENVIRONMENT_COMPONENT.md) | SwiftUI package environment keys (T-320) |
| [SHEETS_COMPONENT.md](./SHEETS_COMPONENT.md) | Fitted sheet layouts (T-320) |
| [WEBVIEW_COMPONENT.md](./WEBVIEW_COMPONENT.md) | `WKWebView` representable (T-320) |
| [DEVICE_COMPONENT.md](./DEVICE_COMPONENT.md) | Device environment (T-321) |
| [LIST_COMPONENT.md](./LIST_COMPONENT.md) | List row layout (T-321) |
| [BUTTON_COMPONENT.md](./BUTTON_COMPONENT.md) | Button styles (T-322) |
| [PAGEVIEW_COMPONENT.md](./PAGEVIEW_COMPONENT.md) | Story pager (T-322) |
| [LABEL_COMPONENT.md](./LABEL_COMPONENT.md) | Label styles (T-323) |
| [TOGGLE_COMPONENT.md](./TOGGLE_COMPONENT.md) | Toggle styles (T-323) |
| [READERS_COMPONENT.md](./READERS_COMPONENT.md) | Reader utilities (T-323) |
| [DYNAMIC_TEXTFIELD_COMPONENT.md](./DYNAMIC_TEXTFIELD_COMPONENT.md) | Dynamic text fields (T-324) |
| [LABELED_CONTENT_COMPONENT.md](./LABELED_CONTENT_COMPONENT.md) | Labeled content (T-324) |
| [PROGRESSVIEW_STYLE_COMPONENT.md](./PROGRESSVIEW_STYLE_COMPONENT.md) | Progress styles (T-324) |
| [COVER_VIEWS_COMPONENT.md](./COVER_VIEWS_COMPONENT.md) | Cover views (T-325) |
| [INTERNAL_VIEWS_COMPONENT.md](./INTERNAL_VIEWS_COMPONENT.md) | Internal views (T-325) |
| [SHAPES_COMPONENT.md](./SHAPES_COMPONENT.md) | Shapes (T-325) |
| [TOOLBAR_CONTENT_COMPONENT.md](./TOOLBAR_CONTENT_COMPONENT.md) | Toolbar content (T-325) |
| [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) | 14 `Swift/Components` domains |
| [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) | `Cache` class; E-009 / **T-660** (T-297) |
| [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md) | `RegexValidationPattern`; E-005 (T-298) |
| [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md) | `DoneSubscriberCancellables`; E-006 (T-299) |
| [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) | `Popup.Transition`; E-001 **closed T-639** |
| [FORMATTER_CODING_FORMAT_STYLE.md](./FORMATTER_CODING_FORMAT_STYLE.md) | `FormatterCodingFormatStyle`; E-010 (T-301) |
| [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) | Conditional `@unchecked` wrappers; **5** site inventory (`audit_sendable_primitives_sites.sh`, **T-425**); E-003–E-004 (T-303) |
| [THEME_COMPONENT.md](./THEME_COMPONENT.md) | SwiftUI `Theme` domain (T-308) |
| [ANALYTICS_COMPONENT.md](./ANALYTICS_COMPONENT.md) | Analytics composite hub (T-309) |
| [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) | 21 `SwiftUI/Components` domains |
| [COCOA_COMPONENT_INDEX.md](./COCOA_COMPONENT_INDEX.md) | 3 `Cocoa/Components` domains |
| [SPACING_SCALE.md](./SPACING_SCALE.md) | Theme layout + frozen `s1`…`s8` |
| [FORMATTING_DEFAULTS.md](./FORMATTING_DEFAULTS.md) | Mask, fraction digits, random bounds |
| [CODING_DEFAULTS.md](./CODING_DEFAULTS.md) | Encode-as-string default; JSON instantiation allowlist (T-348) |
| [TEST_CI_POLICY.md](./TEST_CI_POLICY.md) | CI test policy: compile exclusion, 5 runtime skips, 6 serialized suites |

## Inventories (budgets enforced in CI)

| Doc | Budget |
| --- | --- |
| [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md) | 0 `#warning`s in `Sources/Xcore` |
| [CONCURRENCY_INVENTORY.md](./CONCURRENCY_INVENTORY.md) | 2 `nonisolated(unsafe)` (colocated cache statics **T-658** / **T-662**) |
| [UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md) | 7 `@unchecked Sendable`; **T-439** **1+5+1** (**T-422** / **T-425**; **T-658** E-009e; **T-660**; **T-643** E-002b) |
| [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md) | Reduction queue (ADR 0007) |
| [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) | macOS CI failed patterns + proven reductions (ADR 0009); latest **T-764** on **`15954855`**; prior **T-748** **`9c90a8ef`** |
| [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md) | 16 sites → SSOT docs (T-307) |

## Product gates

| Doc | Use |
| --- | --- |
| [PRODUCT_GATES.md](./PRODUCT_GATES.md) | Pending P-002–**P-005**; **P-002** **T-585**; **P-003** **T-588**; **P-004** **T-672**; **P-005** **T-676**; mesh **T-589**; Sendable **T-439** (**T-446**) |
| [adr/0008-product-gates-index.md](./adr/0008-product-gates-index.md) | ADR for gate index; Sendable **T-446** (**T-480**) |
| [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) | Resolved P-001 |
| [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) | P-003 |
| [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) | P-002 |

## Process

| Doc | Use |
| --- | --- |
| [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md) | Quick start; macOS latest green **`15954855`** ([46735301629](https://github.com/zmian/xcore/actions/runs/46735301629), **T-764**); verify `gh` **success** — not subscriptions alone (**T-752**) |
| [GOVERNANCE_SSOT_MESHES.md](./GOVERNANCE_SSOT_MESHES.md) | Mesh index (T-315) |
| [GOVERNANCE_METRICS.md](./GOVERNANCE_METRICS.md) | Headline budgets (inventories + CI test counts) |
| [TASK_POOL.md](./TASK_POOL.md) | Ready / pending / done tasks |
| [PROGRESS.md](./PROGRESS.md) | Round log |
| [ARCHITECTURE_MAP.md](./ARCHITECTURE_MAP.md) | Layers and boundaries |
| [LAYER_IMPORTS.md](./LAYER_IMPORTS.md) | Cocoa→SwiftUI (4), Swift/Components→UIKit (3) |
| [AUDIT_INDEX.md](./AUDIT_INDEX.md) | All `make audit-architecture` scripts |
| [adr/README.md](./adr/README.md) | Accepted decisions (0001–0010) |
| [adr/0010-platform-live-delegates.md](./adr/0010-platform-live-delegates.md) | Sendable engines + platform delegates (T-287) |

## Commands

```bash
make audit-architecture   # Linux-safe, 44 checks (includes audit index parity)
make build && make test    # macOS / Xcode
```