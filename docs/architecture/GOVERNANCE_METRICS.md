# Governance metrics (enforced snapshot)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md) § Inventories and budgets. Headline budgets agents should not regress without updating source inventories and this file.  
`audit_governance_metrics.sh` compares documented values to live counts and `make audit-architecture` script total.

| Metric | Value |
| --- | --- |
| Architecture audit scripts | 44 |
| `#if !CI` compile-excluded test suites | 1 |
| Runtime CI test skips (`TestEnvironment.isCI`) | 5 |
| Serialized Swift Testing suites (`@Suite(.serialized)`) | 7 |
| Production dependency keys | 14 |
| nonisolated(unsafe) in Sources/Xcore | 2 |
| @unchecked Sendable in Sources/Xcore | 8 |
| @unchecked Sendable site buckets (**T-439**) | 2+5+1 |
| #warning in Sources/Xcore | 0 |
| Swift/Components domains | 14 |
| Swift/Components root primitives | 18 |
| SwiftUI/Components domains | 21 |
| SwiftUI/Components root primitives | 12 |
| SwiftUI/Components domain SSOT docs (min) | 21 |
| Cocoa/Components domains | 3 |
| Cocoa/Components root primitives | 7 |
| Component root primitives (all layers) | 37 |
| Cocoa/Extensions folders | 1 |
| Cocoa/Extensions root files | 23 |
| Cocoa/Blocks files | 4 |
| Cocoa/Protocols files | 1 |
| SwiftUI/Extensions folders | 2 |
| SwiftUI/Extensions root files | 35 |
| Swift/Helpers files | 9 |
| Swift/Protocols files | 4 |
| Swift/PropertyWrappers files | 6 |
| Swift/Extensions domains | 4 |
| Swift/Extensions root files | 24 |
| Swift/Dependencies subfolders | 9 |
| Cocoa→SwiftUI allowlist | 4 |
| Swift/Components→UIKit allowlist | 3 |

Sources: `AUDIT_INDEX.md`, `DEPENDENCY_REGISTRY.md`, `CONCURRENCY_INVENTORY.md`, `UNCHECKED_SENDABLE_INVENTORY.md`, `ENTROPY_INVENTORY.md`, `PRODUCT_GATES.md` (**T-446**), `TEST_CI_POLICY.md`, component indexes, `LAYER_IMPORTS.md`.

Product gates (not counted above): pending **P-002**–**P-005** — [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-446**; gate mesh **T-589**; **P-004** **T-672**; **P-005** **T-676**).