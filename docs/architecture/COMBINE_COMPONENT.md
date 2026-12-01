# Combine component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Swift/Components/Combine/` — publisher utilities behind `#if canImport(Combine)` (T-299). Package `@unchecked` budget **15** (**T-439** **2+5+8**); **1** of **8** component sites (**T-408**).

| Artifact | Role |
| --- | --- |
| `Combine/Publisher+Extensions.swift` | `done(_:)`, void erasure, `DoneSubscriberCancellables` (E-006) |
| `Combine/AnyPublisher+Extensions.swift` | `AnyPublisher` helpers and docs for `done` |
| `Combine/…` | Schedulers, operator extensions |

## `DoneSubscriberCancellables` (E-006)

**Roadmap rank 1** — [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md) § Component spike queue (**T-632**). Requires new design; macOS CI before budget drop.

`Publisher.done(_:)` keeps the sink’s `AnyCancellable` alive until the first value, then removes it from a process-wide set so one-shot subscriptions do not leak.

- Implemented as a private `final class` with `NSRecursiveLock` + `Set<AnyCancellable>`, marked `@unchecked Sendable`.
- **`LockIsolated<Set<AnyCancellable>>` was reverted** — `AnyCancellable` is not `Sendable` when used from `@Sendable` lock paths on macOS CI (T-117 / T-122).

**Do not** delete the holder or switch to `LockIsolated` without a new evidence row and green macOS CI.

## Call-site inventory (T-408 / E-006 spike)

`audit_combine_done_call_sites.sh` budgets **0** production `Publisher.done { … }` calls outside `Swift/Components/Combine/` (Example `Button.done` is unrelated).

| API | In-package callers | Notes |
| --- | --- | --- |
| `Publisher.done(_:)` | **0** | Holder kept for public API; doc-only references in `AnyPublisher+Extensions.swift` |
| `DoneSubscriberCancellables` | Definition only | `audit_unchecked_sendable_ci_holds.sh` |

### Reduction options (do not retry E-006 `LockIsolated`)

1. **Require explicit `AnyCancellable` storage** — deprecate `done`; budget **15→14** if holder deleted and proven on macOS CI.
2. **`@MainActor` one-shot helper** — new API without global cancellable set; migration path for external adopters.
3. **Keep holder** — budget unchanged; this audit prevents silent spread until a redesign ships.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Combine` domain row
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-006
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)