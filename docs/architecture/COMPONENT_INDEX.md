# Swift/Components domain index

Hub: [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md). Domain SSOT mesh: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). Authoritative map of **domain folders** under `Sources/Xcore/Swift/Components/`.  
Root primitives — [SWIFT_COMPONENT_ROOT_PRIMITIVES.md](./SWIFT_COMPONENT_ROOT_PRIMITIVES.md) (`audit_component_index.sh`).

**Total: 14** domain folders (`audit_component_index.sh`).

| Folder | Responsibility |
| --- | --- |
| `Analytics` | Provider stack — [ANALYTICS_COMPONENT.md](./ANALYTICS_COMPONENT.md) |
| `AppError` | Typed errors — [APP_ERROR_COMPONENT.md](./APP_ERROR_COMPONENT.md) |
| `Assets` | Symbol catalogs — [ASSETS_COMPONENT.md](./ASSETS_COMPONENT.md) |
| `Cache` | In-memory `NSCache` wrapper — [CACHE_COMPONENT.md](./CACHE_COMPONENT.md) |
| `Combine` | Publisher helpers — [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md) |
| `Concurrency` | Async streams — [CONCURRENCY_COMPONENT.md](./CONCURRENCY_COMPONENT.md) |
| `Configuration` | `Appliable` — [CONFIGURATION_COMPONENT.md](./CONFIGURATION_COMPONENT.md) |
| `DataStatus` | Loadable models — [DATA_STATUS_COMPONENT.md](./DATA_STATUS_COMPONENT.md) |
| `DatesTimers` | Date, timer, inactivity — [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) (P-002) |
| `Encoding` | Hex, Base64, crypto — [ENCODING_COMPONENT.md](./ENCODING_COMPONENT.md) |
| `FeatureFlag` | Provider composite — [FEATURE_FLAG_COMPONENT.md](./FEATURE_FLAG_COMPONENT.md); [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) |
| `Money` | Currency + appearance — [MONEY_COMPONENT.md](./MONEY_COMPONENT.md) |
| `Transformer` | Value transforms — [TRANSFORMER_COMPONENT.md](./TRANSFORMER_COMPONENT.md) |
| `Validation` | `ValidationRule` builders — [VALIDATION_COMPONENT.md](./VALIDATION_COMPONENT.md) |

## Root primitives (same directory)

**Total: 18** single-file types: `Identifier`, `UserInfoKey`, `StringConverter`, `Version`, `Percentage`, `Observer`, `Weak`, `ReferenceBox`, `Empty`, `Either`, `Count`, `CycledCollection`, `Frequency`, `ElementPosition`, `SelectionType`, `KeyPathRepresentation`, `JSONHelpers`, `URLDescriptor`.

`ValuePublisher` (`Combine/`) shares sendable rules with `ReferenceBox` / `Weak` — [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) (T-303).

Place new **domain** code in a folder; add a row here before merging substantial features.