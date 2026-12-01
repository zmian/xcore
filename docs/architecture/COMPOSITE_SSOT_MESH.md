# Composite registration documentation mesh

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Maps each **dedupe-by-id** composite to layer SSOT (T-312). Policy: [adr/0004-composite-registration.md](./adr/0004-composite-registration.md) · enforcement: `audit_composite_registration.sh`.

| Composite | Layer | SSOT | Audit checks |
| --- | --- | --- | --- |
| `CompositeFeatureFlagProvider` | Swift `FeatureFlag` | [FEATURE_FLAG_COMPONENT.md](./FEATURE_FLAG_COMPONENT.md) | `uniqued(\.id)` + `add` guard |
| `Analytics` (hub) | Swift `Analytics` | [ANALYTICS_COMPONENT.md](./ANALYTICS_COMPONENT.md) | `uniqued(\.id)` on `init` + `register` guard (T-349) |
| `CompositeImageFetcher` | Cocoa `UIImage` | [UIImage_COMPONENT.md](./UIImage_COMPONENT.md) | `uniqued(\.id)` + `add` guard |
| `CompositeImageTransform` | Cocoa `UIImage` | [UIImage_COMPONENT.md](./UIImage_COMPONENT.md) § exception | Must **not** init-dedupe |

**Not composites:** `EventsClient` / `AppPhaseClient` — [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) (ADR 0002; not ADR 0004 lists — [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) § Composite registration, **T-366**).

## Agent rule

Before adding a new “list of providers/fetchers”, extend [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) and either reuse an existing composite type or add an ADR 0004 amendment — do not ship silent parallel dedupe logic.

## Regression tests

Documented in [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) § Regression tests — each layer component doc cites its test name (T-352).

## Related

- [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) · [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md)