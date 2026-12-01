# ADR 0003: Module and file placement boundaries

## Status

Accepted (2026-11-27)

## Context

Xcore uses folder conventions (`Swift/`, `SwiftUI/`, `Cocoa/`) without separate SPM targets. Without enforcement, dependency registration and UI coupling drift across folders and confuse parallel agent work. Placement router: [LAYOUT_INDEXES.md](../LAYOUT_INDEXES.md).

## Decision

### Dependency registration location

- Any `DependencyKey` enum must live in:
  - `Sources/Xcore/Swift/Dependencies/**`, or
  - The documented exception: `Sources/Xcore/SwiftUI/Components/Pond/Pond.swift` ([POND_STORAGE.md](../POND_STORAGE.md)).

### Dependency client files

- Files named `*Client.swift` that extend `DependencyValues` must live under `Swift/Dependencies/`.
- App-specific clients belong in the app target, following ADR 0002.

### Unimplemented diagnostics

- Dependency `unimplemented` variants use `reportIssue` with a `#"Unimplemented: @Dependency(\.key)"#` string (or method-qualified suffix).
- Other unimplemented test doubles (e.g. `UnimplementedAnalyticsProvider`) use `reportIssue` with `#"Unimplemented: Type.method"#`.
- Do not use `IssueReporting.unimplemented` in `Sources/Xcore`.

### UI coupling

- Prefer UIKit/AppKit APIs in `Cocoa/`, SwiftUI in `SwiftUI/`.
- `Swift/Components/` may import SwiftUI for types shared with views (e.g. `Money`); new UIKit-only code should not land there without justification.
- Cross-layer imports are limited to `LAYER_IMPORTS.md`; enforced by `audit_layer_imports.sh` (Cocoa→SwiftUI, Swift/Components→UIKit).

## Consequences

- `audit_module_placement.sh` runs under `make audit-architecture`.
- Pond-backed live clients use a dedicated storage helper file ([SESSION_COUNTER_POND_STORAGE.md](../SESSION_COUNTER_POND_STORAGE.md); canonical example: `SessionCounterPondStorage`).
- New `DependencyKey` types in `Swift/Components` fail CI.
- Agents adding clients follow a single directory rule and [LAYOUT_INDEXES.md](../LAYOUT_INDEXES.md).

## Compliance

Automated: `BuildTools/Scripts/audit_module_placement.sh` · placement [LAYOUT_INDEXES.md](../LAYOUT_INDEXES.md)