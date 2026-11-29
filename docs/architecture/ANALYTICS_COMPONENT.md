# Analytics component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Swift/Components/Analytics/` — multi-provider event hub (T-309).

| Artifact | Role |
| --- | --- |
| `Analytics/Analytics.swift` | Open class; `LockIsolated<State>` for providers + traits |
| `Analytics/Providers/*` | `AnalyticsProvider` conformers; mocks use `LockIsolated` |
| `Tests/XcoreTests/AnalyticsTests.swift` | Registration dedupe, tracking; `initDeduplicatesProvidersWithSameId` (T-349) |

## Composite registration

Provider lists dedupe on **`id`** at `init` (`providers.uniqued(\.id)`, T-349) and `register` — same policy as `CompositeFeatureFlagProvider` and `CompositeImageFetcher` ([COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md), ADR 0004, `audit_composite_registration.sh`).

| Concern | Analytics | FeatureFlag |
| --- | --- | --- |
| Registry owner | `Analytics` instance (`register`) | `FeatureFlag.provider` static composite |
| Dedupe | `uniqued(\.id)` on `init` + `register` | `uniqued(\.id)` + `add` on composite |
| Sendable | `AnalyticsProvider` / hub `Sendable`; state in `LockIsolated` | Flag providers `Sendable` |

Do not add a second dedupe implementation — use the composite pattern or extend this hub.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Analytics` domain row
- [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) — host wires `appMonitoring` / `AppStatus` (not in-package analytics registration)