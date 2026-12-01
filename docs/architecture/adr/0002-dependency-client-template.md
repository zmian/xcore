# ADR 0002: `@Dependency` client file template

## Status

Accepted (2026-11-27)

## Context

Xcore dependency clients should look identical across the module so agents and humans can add services without reinventing structure. ADR 0001 covers key registration; this ADR standardizes the full file shape.

## Decision

### Placement

Agent router: [LAYOUT_INDEXES.md](../LAYOUT_INDEXES.md) · folder rules [DEPENDENCY_LAYOUT.md](../DEPENDENCY_LAYOUT.md).

- Platform / service clients: `Sources/Xcore/Swift/Dependencies/<Name>/`
- Small root clients (`OpenURLClient`, etc.): `Swift/Dependencies/<Client>.swift` with inline `live` (T-176)
- Host-wired subfolder clients (`AppMonitoring`, `AppStatus`): package ships `liveValue: .unimplemented`; apps override at launch (T-177)
- Optional per-variant file split (`PushNotificationsClient` only): `+Noop.swift` / `+Unimplemented.swift` beside `+Live.swift` ([DEPENDENCY_LAYOUT.md](../DEPENDENCY_LAYOUT.md), T-185)
- UI-adjacent storage (`Pond`): `Sources/Xcore/SwiftUI/Components/Pond/` (existing)
- App hosts define app-specific clients in the app target using the same template (see [EVENTS_CLIENT.md](../EVENTS_CLIENT.md) and `EventsClient.swift` doc comment).

### Struct client template

```swift
/// DocC-style overview + Usage example with @Dependency.
public struct ExampleClient: Sendable {
    public let perform: @Sendable () -> Void

    public init(perform: @escaping @Sendable () -> Void) {
        self.perform = perform
    }
}

// MARK: - Variants

extension ExampleClient {
    public static var noop: Self { .init(perform: {}) }

    public static var unimplemented: Self {
        .init {
            reportIssue(#"Unimplemented: @Dependency(\.example)"#)
        }
    }

    // Use `reportIssue`, not `IssueReporting.unimplemented` (see ADR 0003).

    // Prefer `ClientName+Live.swift` for `live` (enforced for all subfolder clients with +Live peers, T-174/T-175).
}

// ClientName+Live.swift
extension ExampleClient {
    public static var live: Self {
        .init { /* real implementation */ }
    }
}

// MARK: - Dependency

extension DependencyValues {
    private enum ExampleClientKey: DependencyKey {
        static let liveValue: ExampleClient = .live
        static let testValue: ExampleClient = .unimplemented
        static let previewValue: ExampleClient = .noop
    }

    public var example: ExampleClient {
        get { self[ExampleClientKey.self] }
        set { self[ExampleClientKey.self] = newValue }
    }
}
```

### Live storage helpers (Pond / persistence)

When `live` reads or writes through `Pond` (or similar), use a small dedicated file in the client folder (e.g. `SessionCounterPondStorage.swift`, T-170). Do **not** add `extension Pond` on `*+Live.swift`; enforced by `audit_module_placement.sh`.

### E-007 sync live engines (`+LiveEngine`)

When `live` uses a sync **E-007** `LockIsolated` holder, put the live engine in `ClientName+LiveEngine.swift` and wiring in `ClientName+Live.swift` (**T-611**–**T-618**; [DEPENDENCY_LAYOUT.md](../DEPENDENCY_LAYOUT.md)). Wiring: [DEPENDENCY_LIVE_WIRING.md](../DEPENDENCY_LIVE_WIRING.md) § Sync engines; enforced by `audit_dependency_layout.sh`.

### Platform live delegates

When `live` needs UIKit/MapKit `NSObject` delegates, keep an E-012 `Sendable` engine in `ClientName+Live.swift` and put the `Live…Delegate` type in `ClientName+LiveDelegate.swift` (ADR [0010](./0010-platform-live-delegates.md); **T-597**–**T-601**). Wiring patterns: [DEPENDENCY_LIVE_WIRING.md](../DEPENDENCY_LIVE_WIRING.md); enforced by `audit_unchecked_sendable_ci_holds.sh` and `audit_dependency_layout.sh`.

### `EventsClient` (pub/sub template)

When many senders and subscribers share an event enum, use `EventsClient<Event>` (`send` + `receive` publisher) instead of a closure struct. The package registers **one** production key: `AppPhaseClient` = `EventsClient<AppPhase>` (`appPhase`). SSOT: [EVENTS_CLIENT.md](../EVENTS_CLIENT.md). Generic behavior: `EventsClientTests`; production key: `AppPhaseClientTests`.

`EventsClient` is **not** an ADR 0004 composite provider list — contrast [COMPOSITE_REGISTRATION.md](../COMPOSITE_REGISTRATION.md) § Event bus (not a composite) and [DEPENDENCY_REGISTRY.md](../DEPENDENCY_REGISTRY.md) § Composite registration (**T-366**; mesh **T-349–T-354**).

### Protocol client (exceptional)

Protocol-based dependency clients are not used in Xcore production keys (`AddressSearchClient` converged to struct — T-107).

### Variants

| Variant | Purpose |
| --- | --- |
| `live` | Production behavior |
| `unimplemented` | Tests and missing overrides (`testValue`) |
| `noop` / `empty` | Previews and passive defaults (`previewValue`) |

## Consequences

- Audits in `audit_dependency_keys.sh` enforce `testValue` and, when `noop`/`empty` exists nearby, `previewValue`.
- Live placement is enforced by `audit_dependency_layout.sh` against [DEPENDENCY_LAYOUT.md](../DEPENDENCY_LAYOUT.md): subfolder `*+Live.swift` / E-007 `*+LiveEngine.swift` (**T-611**–**T-612**), four root inline-`live` clients (`ROOT_INLINE_LIVE`), and host-wired `AppMonitoring` / `AppStatus` (`HOST_WIRED`, T-174–T-177).
- Per-key live categories: [DEPENDENCY_REGISTRY.md](../DEPENDENCY_REGISTRY.md) § Live wiring (`audit_dependency_registry.sh`, T-179).
- Client shape / host-wired count: `audit_dependency_client_shapes.sh` + [ENTROPY_INVENTORY.md](../ENTROPY_INVENTORY.md) (T-178).
- Event hub + per-key tests: [EVENTS_CLIENT.md](../EVENTS_CLIENT.md), [DEPENDENCY_CLIENT_TESTS.md](../DEPENDENCY_CLIENT_TESTS.md) (`audit_dependency_client_tests.sh`, T-198+).
- Root vs host-wired: [ROOT_DEPENDENCY_CLIENTS.md](../ROOT_DEPENDENCY_CLIENTS.md), [HOST_WIRED_DEPENDENCY_CLIENTS.md](../HOST_WIRED_DEPENDENCY_CLIENTS.md) (`audit_dependency_layout.sh`, T-212–T-213).
- Agent entry points: [GOVERNANCE_SUMMARY.md](../GOVERNANCE_SUMMARY.md), root `AGENTS.md` (T-181–T-182).
- New clients that copy this template pass CI without additional checklist steps.