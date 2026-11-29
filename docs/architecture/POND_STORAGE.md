# Pond storage (`@Dependency(\.pond)`)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for the **Pond** dependency and its deliberate placement outside `Swift/Dependencies/` (ADR 0003).

## Placement

| Item | Location |
| --- | --- |
| `Pond` type + `DependencyKey` | `Sources/Xcore/SwiftUI/Components/Pond/Pond.swift` |
| Dependency key | `pond` ([DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md)) |
| Tests | `Tests/XcoreTests/PondTests.swift` ([DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md); `@Suite(.serialized)`) |

Only this file may define a production `DependencyKey` outside `Swift/Dependencies/` — enforced by `audit_module_placement.sh`.

## Clients using Pond

Do not add `extension Pond` on `*+Live.swift`. Use a folder-local storage helper — canonical example: [SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md).

## Product debt (not a product gate)

**Pond → Point-Free [Shared](https://github.com/pointfreeco/swift-sharing)** is tracked as large, deliberate migration debt ([ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md)). Pond remains canonical until product approves replacement. Agents must not start a Shared migration in passing; expand audits/docs only unless explicitly tasked.

## Enforcement

- `audit_module_placement.sh` — single Pond `DependencyKey` allowlist.
- `DEPENDENCY_CLIENT_TESTS.md` — `pond` test path.