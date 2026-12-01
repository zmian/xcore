# Combine component

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `Swift/Components/Combine/` — publisher utilities behind `#if canImport(Combine)` (T-299). Package `@unchecked` budget **12** (**T-439** **2+5+5**). Further reductions document budget **12→11** targets (E-005 spike rank **1**).

| Artifact | Role |
| --- | --- |
| `Combine/Publisher+Extensions.swift` | `done(_:)`, void erasure; **E-006 resolved T-633** |
| `Combine/AnyPublisher+Extensions.swift` | `AnyPublisher` helpers and docs for `done` |
| `Combine/…` | Schedulers, operator extensions |

## `Publisher.done(_:)` (E-006 **closed T-633**)

One-shot subscription: file-private `DoneSubscriptionLifetime` per `done(_:)` call retains the sink’s `AnyCancellable` until the first value (no process-wide set, no `@unchecked Sendable`). Holder must live at file scope — nested types inside generic `done` fail macOS CI (**T-634**, [run 46554210139](https://github.com/zmian/xcore/actions/runs/46554210139)).

- **Do not** restore `DoneSubscriberCancellables` or `LockIsolated<Set<AnyCancellable>>` — [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) (E-006).
- macOS green **`bb5579c5`** ([run 46555042458](https://github.com/zmian/xcore/actions/runs/46555042458)) — **T-634**; budget **15→14** (**T-633**). Package budget is **12** post **T-637**; further reductions document budget **12→11** only if `done` is deleted with macOS proof.

## Call-site inventory (T-408)

`audit_combine_done_call_sites.sh` budgets **0** production `Publisher.done { … }` calls outside `Swift/Components/Combine/` (Example `Button.done` is unrelated).

| API | In-package callers | Notes |
| --- | --- | --- |
| `Publisher.done(_:)` | **0** | Public API; doc references in `AnyPublisher+Extensions.swift` |
| `DoneSubscriptionLifetime` | `Publisher+Extensions.swift` only | `audit_unchecked_sendable_ci_holds.sh` (**T-633**) |

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `Combine` domain row
- [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md) § Component spike queue — rank **1** **closed T-633**; rank **2** **E-010**
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) — E-006 historical holds