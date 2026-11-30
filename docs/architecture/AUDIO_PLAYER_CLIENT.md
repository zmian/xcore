# Audio player client

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Canonical shape and live engine layout for `AudioPlayerClient` (struct client per ADR 0002).

## Public API

| Item | Value |
| --- | --- |
| Type | `struct AudioPlayerClient: Sendable` |
| Dependency key | `audioPlayer` |
| Location | `Swift/Dependencies/AudioPlayerClient/` |
| Variants | `.live`, `.noop`, `.unimplemented` (folder split) |

Closure field: `play` (`AudioFile`).

## Live implementation

| Type | Role |
| --- | --- |
| `LiveAudioClient` | `@unchecked Sendable` engine — `AVAudioPlayer` behind `NSLock` (**E-011**) |
| `AudioPlayerClient.live` | Sync **E-007** — `LockIsolated(LiveAudioClient())` + `withValue { $0.play($1) }` |

Do not mark `LiveAudioClient` plain `Sendable` or bridge `AVAudioPlayer` with `LockIsolated` alone (E-011).

### E-011 design queue (**T-608**)

| Attempt | Pattern | macOS CI | Verdict |
| --- | --- | --- | --- |
| T-254 | `Sendable` struct + `LockIsolated<AVAudioPlayer?>` | failed `f9df3b6d` | Rejected — `withValue` / player capture ([UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) **E-011**) |
| Current | `LiveAudioClient` + `NSLock` + `LockIsolated` on `.live` only (**E-007**) | green at split track **`4cab0561`** | **Canonical** until a new design passes CI |

Next budget drop requires a **new** concurrency story for `AVAudioPlayer` (not a reopen of T-254). Product gates: [PRODUCT_GATES.md](./PRODUCT_GATES.md).

Wiring: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md).

## `@unchecked` site (**T-422**)

| Symbol | File | Inventory |
| --- | --- | --- |
| `LiveAudioClient` | `AudioPlayerClient+Live.swift` | [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) § Site inventory |

Budgeted by `audit_dependency_unchecked_sendable_sites.sh` (**3** dependency sites).

## Enforcement

- `audit_dependency_unchecked_sendable_sites.sh` — `LiveAudioClient` listed (**T-422**).
- `audit_unchecked_sendable_ci_holds.sh` — E-007 holder on `.live`; E-011 engine shape.
- `audit_dependency_client_shapes.sh` — this doc + struct client (live engine shape: `ci_holds` for E-007/E-011).
- `audit_dependency_layout.sh` — `+Live` in `AudioPlayerClient+Live.swift`.

## Related

- `AGENTS.md` · [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (`audioPlayer`)
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) (E-011)