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
| `LiveAudioClient` | `@unchecked Sendable` engine — `AVAudioPlayer` behind `NSLock` (**E-011**) — `AudioPlayerClient+LiveEngine.swift` (**T-611**) |
| `AudioPlayerClient.live` | Sync **E-007** — `LockIsolated(LiveAudioClient())` + `withValue { $0.play($1) }` — `AudioPlayerClient+Live.swift` |

Do not mark `LiveAudioClient` plain `Sendable` or bridge `AVAudioPlayer` with `LockIsolated` alone (E-011).

### E-011 design queue (**T-608**)

| Attempt | Pattern | macOS CI | Verdict |
| --- | --- | --- | --- |
| T-254 | `Sendable` struct + `LockIsolated<AVAudioPlayer?>` | failed `f9df3b6d` | Rejected — `withValue` / player capture ([UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) **E-011**) |
| Current | `LiveAudioClient` + `NSLock` + `LockIsolated` on `.live` only (**E-007**); engine file **`+LiveEngine`** (**T-611**) | green **`57e7ae81`** ([run 46541650184](https://github.com/zmian/xcore/actions/runs/46541650184)) | **Canonical** until a new design passes CI |

Next budget drop requires a **new** concurrency story for `AVAudioPlayer` (not a reopen of T-254). Product gates: [PRODUCT_GATES.md](./PRODUCT_GATES.md).

### E-011 agent exploration gate (**T-622**)

Before landing code, confirm:

1. Design is **not** listed in [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) **E-011** (no `LockIsolated<AVAudioPlayer?>`, no plain `Sendable` struct engine).
2. **E-007** holder stays on `AudioPlayerClient+Live.swift`; engine stays in `AudioPlayerClient+LiveEngine.swift` (**T-611**).
3. Plan includes macOS CI + `UNCHECKED_SENDABLE_INVENTORY.md` / `GOVERNANCE_METRICS.md` budget **16 → 15**.
4. `audit_unchecked_sendable_ci_holds.sh` updated before claiming success.

Wiring: [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md).

## `@unchecked` site (**T-422**)

| Symbol | File | Inventory |
| --- | --- | --- |
| `LiveAudioClient` | `AudioPlayerClient+LiveEngine.swift` | [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) § Site inventory |

Budgeted by `audit_dependency_unchecked_sendable_sites.sh` (**3** dependency sites).

## Enforcement

- `audit_dependency_unchecked_sendable_sites.sh` — `LiveAudioClient` listed (**T-422**).
- `audit_unchecked_sendable_ci_holds.sh` — E-007 holder on `.live`; E-011 engine shape.
- `audit_dependency_client_shapes.sh` — this doc + struct client (live engine shape: `ci_holds` for E-007/E-011).
- `audit_dependency_layout.sh` — `+Live` wiring vs `+LiveEngine` (**T-611**); required `AudioPlayerClient+LiveEngine.swift`.

## Related

- `AGENTS.md` · [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (`audioPlayer`)
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) (E-011)