# Sendable primitives (`@unchecked` conditional)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for **shared wrapper types** that use conditional `@unchecked Sendable` when a stored value is only `Sendable` at use sites (T-303). Package-wide budget **15** (**T-439** **2+5+8** — **5** primitive sites, § Site inventory **T-425**). These are not domain folders — they live in Components roots, Combine, or Cocoa protocols.

| Location | Type | Why `@unchecked` | CI |
| --- | --- | --- | --- |
| `ReferenceBox.swift` | `ReferenceBox` / `MutableReferenceBox` | Box may hold class instances; conditional on `Value: Sendable` | Inventory only |
| `Weak.swift` | `Weak` | Weak reference wrapper; conditional on `Value: Sendable` | Inventory only |
| `Combine/ValuePublisher.swift` | `ValuePublisher` | Wraps `CurrentValueSubject` (not `Sendable`) | **E-004** (`ci_holds`) |
| `Cocoa/.../ExtensibleByAssociatedObject.swift` | `AssociatedObjectKey` | Owns `UnsafeRawPointer` token | **E-003** (`ci_holds`) |

## Site inventory (**T-425**)

`audit_sendable_primitives_sites.sh` budgets **5** conditional `@unchecked Sendable` annotations across **4** files:

| Symbol | File |
| --- | --- |
| `ReferenceBox` | `Swift/Components/ReferenceBox.swift` |
| `MutableReferenceBox` | `Swift/Components/ReferenceBox.swift` |
| `Weak` | `Swift/Components/Weak.swift` |
| `ValuePublisher` | `Swift/Components/Combine/ValuePublisher.swift` |
| `AssociatedObjectKey` | `Cocoa/Protocols/ExtensibleByAssociatedObject.swift` |

Do not add primitive `@unchecked` sites without updating this table, [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md), and the audit.

## E-003 — `AssociatedObjectKey`

Plain `Sendable` was reverted (T-118): stored `UnsafeRawPointer` is not `Sendable` on macOS strict concurrency. Tokens stay **immutable** after `init`; use `static let` keys only ([ADR 0006](./adr/0006-associated-object-keys.md), `audit_associated_object_keys.sh`).

## E-004 — `ValuePublisher`

Conditional plain `Sendable` was reverted (T-119): `CurrentValueSubject` in a stored property fails strict concurrency even when `Output: Sendable`.

**Do not** remove `@unchecked` or store the subject in `LockIsolated` without macOS CI proof.

## Agent rule

Prefer `LockIsolated`, frozen `static let`, or redesign before new `@unchecked` sites ([UNCHECKED_SENDABLE_INVENTORY.md](./UNCHECKED_SENDABLE_INVENTORY.md)). These four primitives are **approved** conditional erasure — do not “fix” them with the failed patterns in [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md).

## Related

- [FOUNDATION_INDEXES.md](./FOUNDATION_INDEXES.md) · [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) (root primitives)
- [COMBINE_COMPONENT.md](./COMBINE_COMPONENT.md) — other Combine concurrency notes
- [COCOA_SUPPORTING_INDEX.md](./COCOA_SUPPORTING_INDEX.md) — associated-object protocol