# Host-wired dependency clients

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for production dependency keys whose **`liveValue` ships as `.unimplemented`** in the Xcore package. The **host app** (or Example) assigns real behavior at launch. Enforced by `HOST_WIRED` in `audit_dependency_layout.sh` and [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md).

| Key | Folder | Package `liveValue` | Host responsibility |
| --- | --- | --- | --- |
| `appMonitoring` | `AppMonitoring/` | `.unimplemented` | Analytics, logging, crash reporting SDK |
| `appStatus` | `AppStatus/` | `.unimplemented` | Session state, cache refresh, status publishers |

## Package constraints

1. **No** `*+Live.swift` under these folders in `Sources/Xcore` (live wiring lives in the app target).
2. **`testValue`** remains `.unimplemented` unless a future ADR/product gate says otherwise (unlike **P-003** `appPhase`, which uses `.live` in tests).
3. Injection tests in the package use `withDependencies` overrides — see [DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md).

## Adding another host-wired key

Requires updating `HOST_WIRED` in `audit_dependency_layout.sh`, `DEPENDENCY_REGISTRY.md` live wiring, [ENTROPY_INVENTORY.md](./ENTROPY_INVENTORY.md) host-wired count (**2** today), and this doc.

## Related

- Root inline clients (opposite pattern): [ROOT_DEPENDENCY_CLIENTS.md](./ROOT_DEPENDENCY_CLIENTS.md)
- Subfolder `+Live` clients: [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md)