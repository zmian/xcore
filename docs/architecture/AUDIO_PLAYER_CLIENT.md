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
| `LiveAudioClient` | plain `Sendable` — hops to `@MainActor` `LiveAudioPlayerSession` for `AVAudioPlayer` (**E-011**, **T-627**) — `AudioPlayerClient+LiveEngine.swift` |
| `AudioPlayerClient.live` | Sync **E-007** — `LockIsolated(LiveAudioClient())` + `withValue { $0.play($1) }` — `AudioPlayerClient+Live.swift` |

Do not store `AVAudioPlayer` in `LockIsolated<AVAudioPlayer?>` or use a plain `Sendable` **struct** engine (E-011 / T-254).

### E-011 design queue (**T-608**)

| Attempt | Pattern | macOS CI | Verdict |
| --- | --- | --- | --- |
| T-254 | `Sendable` struct + `LockIsolated<AVAudioPlayer?>` | failed `f9df3b6d` | Rejected — `withValue` / player capture ([UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) **E-011**) |
| T-260 | `@unchecked` class + `NSLock` | green **`57e7ae81`** | Superseded by **T-627** |
| **T-627** | plain `Sendable` class + `@MainActor` session | green **`e0391d82`** ([run 46550837226](https://github.com/zmian/xcore/actions/runs/46550837226)) | **Canonical** — no dependency `@unchecked` |

Product gates: [PRODUCT_GATES.md](./PRODUCT_GATES.md).

### E-011 agent exploration gate (**T-622**) — closed **T-627**

Completed for **T-627**: new design (not T-254); E-007 holder on `+Live` / engine on `+LiveEngine`; inventories and `ci_holds` updated; await macOS CI proof.

## Sendable engine (**T-627**)

| Symbol | File | Notes |
| --- | --- | --- |
| `LiveAudioClient` | `AudioPlayerClient+LiveEngine.swift` | No `@unchecked`; session retention on main actor |

No longer in dependency `@unchecked` site inventory (**T-422**).

## Enforcement

- `audit_dependency_unchecked_sendable_sites.sh` — expects plain `LiveAudioClient` (no `@unchecked`).
- `audit_unchecked_sendable_ci_holds.sh` — E-007 holder on `.live`; **T-627** engine shape.
- `audit_dependency_client_shapes.sh` — this doc + struct client.
- `audit_dependency_layout.sh` — `+Live` wiring vs `+LiveEngine` (**T-611**).

## Related

- `AGENTS.md` · [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) (`audioPlayer`)
- [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) (E-011 failed patterns)
- [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md)