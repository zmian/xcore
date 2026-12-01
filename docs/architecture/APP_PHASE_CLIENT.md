# App phase client (P-003)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `AppPhaseClient` (`EventsClient<AppPhase>`) and its **live** dependency defaults in tests.

## Shape

| Item | Value |
| --- | --- |
| Type | `typealias AppPhaseClient = EventsClient<AppPhase>` |
| Dependency key | `appPhase` |
| `liveValue` | `.live` |
| `testValue` | **`.live`** (exception) |
| `previewValue` | **`.live`** (exception) |

## Module layout (**T-544**)

| File | Responsibility |
| --- | --- |
| `AppPhaseClient.swift` | `AppPhase` enum, `AppPhaseClient` typealias, `DependencyValues` |
| `AppPhase+Conformances.swift` | `ScenePhase` bridge, `Equatable` / `Hashable`, analytics + logging |
| `AppPhasePayloadSnapshotEncoding.swift` | ADR 0012 JSON/plist encode SSOT (**T-575**) |
| `AppPhaseRemoteNotificationPayload.swift` | Sendable APNs `userInfo` JSON snapshot (**T-546**, ADR 0012); uses encoding SSOT (**T-574**) |
| `AppPhaseLaunchAndOpenURLPayload.swift` | Launch + open-URL option snapshots (**T-548**, ADR 0012) |
| `AppPhaseUserActivitySnapshot.swift` | Handoff snapshot (**T-549**, ADR 0012) |
| `PhaseForwarderAppDelegate.swift` | **Integration SSOT** (delegate wiring + usage guide) |
| `AppPhaseOperation.swift` | Delayed work tied to phases |

ADR **0012** dependency payload track closed (**T-546–T-550**); JSON encode SSOT closed (**T-574–T-575**) — [adr/0012-sendable-event-payloads.md](./adr/0012-sendable-event-payloads.md). Product gate **P-003** governs defaults only.

## Why test uses `.live`

`AppPhase` drives lifecycle integration (delegate forwarding, delayed operations, stream receivers). Tests that assert real phase transitions need a functional hub:

| Test file | Behavior under test |
| --- | --- |
| `AppPhaseClientTests` | Send/receive phase events through `.live` |
| `AppPhaseOperationTests` | `AppPhaseOperation` executes on `.background` / `.willEnterForeground` (timing skips on CI) |

Defaulting to `.unimplemented` would force every suite to override `appPhase`, add noise to `DependencyKeyDefaultsTests`, and break stream semantics tests that expect delivery.

## Concurrency (not P-003)

`AppPhase` is plain **`Sendable`** after ADR 0012 payload snapshots (**T-546–T-550**). Registration failures use ``AppPhaseRemoteNotificationRegistrationFailure`` instead of `NSError`. **P-003** governs dependency `testValue` / `previewValue` only. Enforced: `audit_unchecked_sendable_ci_holds.sh` (T-550).

## Sendable coupling (**T-446**)

`AppPhase` is **not** an `@unchecked` dependency site (**T-550**). Product index: [PRODUCT_GATES.md](./PRODUCT_GATES.md) (**T-446**; doc mesh **T-587–T-589**); reduction queue: [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md).

## Product gate (P-003)

Switching `testValue` / `previewValue` to `.unimplemented` is allowed only when:

1. All phase tests use explicit `withDependencies { $0.appPhase = … }` overrides documented here.
2. `DependencyKeyDefaultsTests` expectations are updated.
3. `DEPENDENCY_REGISTRY.md` exception row and `audit_dependency_keys.sh` allowlist are removed in the same change.

## Enforcement

- `audit_dependency_keys.sh` — requires `testValue` / `previewValue` `.live` and registry **P-003** row.
- `audit_dependency_client_shapes.sh` — sole `EventsClient` typealias client.
- `audit_product_gates.sh` — `PRODUCT_GATES.md` P-003 row links this doc.

## Related

- [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) — generic `EventsClient` template (not a composite list; **T-349–T-354**)
- [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md) — Key default exceptions; § Composite registration (components, not DI keys)
- [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) — event bus vs provider dedupe (ADR 0004)
- [TEST_CI_POLICY.md](./TEST_CI_POLICY.md) — `AppPhaseOperationTests` CI timing skips
- [TASK_POOL.md](./TASK_POOL.md) — **P-003**; doc mesh **T-588**