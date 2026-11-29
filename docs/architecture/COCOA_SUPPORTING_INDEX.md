# Cocoa supporting areas (Blocks & Protocols)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). UIKit integration primitives outside `Cocoa/Components/`.  
Components: [COCOA_COMPONENT_INDEX.md](./COCOA_COMPONENT_INDEX.md) via [COMPONENT_INDEXES.md](./COMPONENT_INDEXES.md).

**Blocks files: 4** · **Protocols files: 1** (`audit_cocoa_supporting_index.sh`).

## Blocks (`Cocoa/Blocks/`)

Block-based target/action wiring for controls, gestures, and mail compose.

| File | Role |
| --- | --- |
| `UIControl+Blocks.swift` | Control target-action with closures |
| `UIGestureRecognizer+Blocks.swift` | Gesture handlers with associated storage |
| `MFMailComposeViewController+Blocks.swift` | Mail compose completion blocks |
| `TargetActionBlockRepresentable.swift` | Shared representable for block actions |

## Protocols (`Cocoa/Protocols/`)

| File | Role |
| --- | --- |
| `ExtensibleByAssociatedObject.swift` | `AssociatedObjectKey` associated-object API (inout-key overloads removed T-246; ADR 0006) |