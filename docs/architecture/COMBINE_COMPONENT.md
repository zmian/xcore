# Combine component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Swift/Components/Combine/` — publisher utilities behind `#if canImport(Combine)` (T-299).

| Artifact | Role |
| --- | --- |
| `Combine/Publisher+Extensions.swift` | `done(_:)`, void erasure, `DoneSubscriberCancellables` (E-006) |
| `Combine/AnyPublisher+Extensions.swift` | `AnyPublisher` helpers and docs for `done` |
| `Combine/…` | Schedulers, operator extensions |

## `DoneSubscriberCancellables` (E-006)

`Publisher.done(_:)` keeps the sink’s `AnyCancellable` alive until the first value, then removes it from a process-wide set so one-shot subscriptions do not leak.

- Implemented as a private `final class` with `NSRecursiveLock` + `Set<AnyCancellable>`, marked `@unchecked Sendable`.
- **`LockIsolated<Set<AnyCancellable>>` was reverted** — `AnyCancellable` is not `Sendable` when used from `@Sendable` lock paths on macOS CI (T-117 / T-122).

**Do not** delete the holder or switch to `LockIsolated` without a new evidence row and green macOS CI.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Combine` domain row
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-006
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md)