# FeatureFlag component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Swift/Components/FeatureFlag/` — static composite provider stack (T-310).

| Artifact | Role |
| --- | --- |
| `FeatureFlag.swift` / `FeatureFlag+Key.swift` | Typed keys and value resolution |
| `FeatureFlag+Providers.swift` | `LockIsolated<CompositeFeatureFlagProvider>`; `register` / `unregister` |
| `FeatureFlagProvider+Composite.swift` | Init `uniqued(\.id)` + `add` duplicate guard (ADR 0004) |
| `Tests/XcoreTests/Components/FeatureFlagTests.swift` | Provider registration, key reads; `compositeInitDeduplicatesProvidersWithSameId` |

## Composite registration

**Canonical static hub:** `FeatureFlag.provider` behind `LockIsolated` storage — contrast with instance-based [Analytics](./ANALYTICS_COMPONENT.md).

| Concern | FeatureFlag | Analytics |
| --- | --- | --- |
| Entry API | `FeatureFlag.register(_:)` | `analytics.register(_:)` |
| Dedupe | `CompositeFeatureFlagProvider` `uniqued(\.id)` + `add` | `uniqued(\.id)` on `init` + `register` guard (T-349) |
| Default provider | `ProcessInfoEnvironmentVariablesFeatureFlagProvider` | None in type |

Shared policy: [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) · `audit_composite_registration.sh`.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `FeatureFlag` domain row
- [adr/0005-metadata-and-theme-globals.md](./adr/0005-metadata-and-theme-globals.md) — metadata SSOT mentions `FeatureFlag.provider`