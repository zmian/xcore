# UIImage component (Cocoa)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Cocoa/Components/UIImage/` — image fetch and transform pipelines (T-311).

| Artifact | Role |
| --- | --- |
| `ImageFetcher/ImageFetcher+Composite.swift` | `CompositeImageFetcher` — dedupe by `id` (ADR 0004) |
| `ImageTransform/ImageTransform+Composite.swift` | `CompositeImageTransform` — **no** init dedupe (pipeline exception) |
| SDWebImage integration | Fetcher implementations under `ImageFetcher/` |
| `Tests/XcoreTests/ImageFetcherCompositeTests.swift` | `initDeduplicatesFetchersWithSameId` (ADR 0004) |

## Composite registration

| Type | Dedupe on init + `add` | Doc |
| --- | --- | --- |
| `CompositeImageFetcher` | Yes | This file + [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) |
| `CompositeImageTransform` | **No** — same `id` may repeat in a pipeline | [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) § exception |

Enforced: `audit_composite_registration.sh` (fetcher must `uniqued(\.id)`; transform must not).

## Related

- [COCOA_COMPONENT_INDEX.md](./COCOA_COMPONENT_INDEX.md) — `UIImage` domain row
- [ANALYTICS_COMPONENT.md](./ANALYTICS_COMPONENT.md) · [FEATURE_FLAG_COMPONENT.md](./FEATURE_FLAG_COMPONENT.md) — Swift-layer composite hubs