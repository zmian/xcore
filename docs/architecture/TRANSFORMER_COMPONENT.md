# Transformer component

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `Swift/Components/Transformer/` — sync and async value transforms (T-318).

| Artifact | Role |
| --- | --- |
| `Transformer.swift` | Synchronous `Transformer` protocol |
| `AsyncTransformer.swift` | Async variant for pipeline stages |

## Rules

- One transform type per file pair; extend existing protocols rather than ad-hoc `(Input) -> Output` aliases in feature folders.
- Image pipeline composites: [UIImage_COMPONENT.md](./UIImage_COMPONENT.md) (Cocoa).

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Transformer` row