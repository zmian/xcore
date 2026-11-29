# Composite registration (provider / fetcher lists)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for duplicate-id registration in Xcore composites. Full decision record: [adr/0004-composite-registration.md](./adr/0004-composite-registration.md).

## Canonical composites

| Type | File | Dedupe on init + `add` |
| --- | --- | --- |
| `CompositeFeatureFlagProvider` | `Swift/Components/FeatureFlag/Core/Providers/FeatureFlagProvider+Composite.swift` | Yes |
| `CompositeImageFetcher` | `Cocoa/Components/UIImage/ImageFetcher/ImageFetcher+Composite.swift` | Yes |
| `Analytics` | `Swift/Components/Analytics/` (instance `register` / `finalProviders`) | Yes (by provider id) — [ANALYTICS_COMPONENT.md](./ANALYTICS_COMPONENT.md) |

## Exception (no init dedupe)

| Type | File | Why |
| --- | --- | --- |
| `CompositeImageTransform` | `Cocoa/Components/UIImage/ImageTransform/ImageTransform+Composite.swift` | Pipeline may repeat same `id` (e.g. alpha twice) |

## Event bus (not a composite)

Lifecycle events use `EventsClient` / `AppPhaseClient` — see [EVENTS_CLIENT.md](./EVENTS_CLIENT.md), not a parallel registration list.

## Enforcement

- `audit_composite_registration.sh` — init `uniqued(\.id)`, `add` duplicate guard; `CompositeImageTransform` must **not** use init dedupe.
- [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md) — multiple implementations row.