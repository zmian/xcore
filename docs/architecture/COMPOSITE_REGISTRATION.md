# Composite registration (provider / fetcher lists)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for duplicate-id registration in Xcore composites. Full decision record: [adr/0004-composite-registration.md](./adr/0004-composite-registration.md). Layer SSOT mesh: [COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md) (T-312).

## Canonical composites

| Type | File | Dedupe on init + `add` |
| --- | --- | --- |
| `CompositeFeatureFlagProvider` | `Swift/Components/FeatureFlag/Core/Providers/FeatureFlagProvider+Composite.swift` | Yes — [FEATURE_FLAG_COMPONENT.md](./FEATURE_FLAG_COMPONENT.md) |
| `CompositeImageFetcher` | `Cocoa/Components/UIImage/ImageFetcher/ImageFetcher+Composite.swift` | Yes — [UIImage_COMPONENT.md](./UIImage_COMPONENT.md) |
| `Analytics` | `Swift/Components/Analytics/` (instance `register` / `finalProviders`) | Yes (by provider id) — [ANALYTICS_COMPONENT.md](./ANALYTICS_COMPONENT.md) |

## Exception (no init dedupe)

| Type | File | Why |
| --- | --- | --- |
| `CompositeImageTransform` | `Cocoa/Components/UIImage/ImageTransform/ImageTransform+Composite.swift` | Pipeline may repeat same `id` — [UIImage_COMPONENT.md](./UIImage_COMPONENT.md) |

## Event bus (not a composite)

Lifecycle events use `EventsClient` / `AppPhaseClient` — see [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) (ADR 0002), not ADR 0004 provider/fetcher lists. DI registry boundary: [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) § Composite registration (components, not DI keys) (**T-366**). Mesh index: [GOVERNANCE_SSOT_MESHES.md](./GOVERNANCE_SSOT_MESHES.md) (**T-383**).

## Enforcement

- `audit_composite_registration.sh` — init `uniqued(\.id)`, `add`/`register` duplicate guard on all three composites; `CompositeImageTransform` must **not** use init dedupe.
- [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md) — multiple implementations row.

## Regression tests (init dedupe)

| Composite | Test |
| --- | --- |
| `CompositeFeatureFlagProvider` | `FeatureFlagTests.compositeInitDeduplicatesProvidersWithSameId` |
| `CompositeImageFetcher` | `ImageFetcherCompositeTests.initDeduplicatesFetchersWithSameId` |
| `Analytics` | `AnalyticsTests.initDeduplicatesProvidersWithSameId` (T-349) |