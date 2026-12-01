# Swift component root primitives

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for **single-file** types at `Swift/Components/*.swift` (T-331).

| File | Role |
| --- | --- |
| `Identifier` | Typed identifiers |
| `UserInfoKey` | Metadata keys (ADR 0005) |
| `StringConverter` | String conversion helpers |
| `Version` | Version parsing / display |
| `Percentage` | Percentage value type |
| `Observer` | Observer token |
| `ReferenceBox` | Reference holder — [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) |
| `Weak` | Weak reference box — [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md) |
| `Empty` | Empty type marker |
| `Either` | Either enum |
| `Count` | Counting helpers |
| `CycledCollection` | Cycled sequence |
| `Frequency` | Frequency enum |
| `ElementPosition` | Collection position |
| `SelectionType` | Selection modes |
| `KeyPathRepresentation` | Key path erasure |
| `JSONHelpers` | JSON utilities |
| `URLDescriptor` | URL metadata |

## Rules

- Cross-cutting value types stay here until they grow into a folder + domain doc.
- Conditional `@unchecked Sendable` on `ReferenceBox`, `Weak` (and `ValuePublisher` in `Combine/`) — do not “fix” via reverted patterns; [SENDABLE_PRIMITIVES.md](./SENDABLE_PRIMITIVES.md).

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md)