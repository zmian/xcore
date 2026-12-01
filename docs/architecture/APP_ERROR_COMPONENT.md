# AppError component

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `Swift/Components/AppError/` — user-facing errors and `Result` ergonomics (T-317).

| Artifact | Role |
| --- | --- |
| `AppError.swift` | Concrete `AppError` struct (`UserInfoContainer`, `MutableAppliable`) |
| `AppErrorProtocol.swift` | Protocol for typed app errors |
| `AppError+General.swift` | Shared factory cases (e.g. `.general`) |
| `AppError+Properties.swift` | Derived properties |
| `AppResult.swift` | `Result` aliases and helpers |
| `Tests/...` | Error equality, localization hooks |

## Boundaries

- **Models** (`DataStatus.failure`, dependency clients) surface `Error`; prefer **`AppError`** or conformers of `AppErrorProtocol` for user-visible copy — not raw `NSError` strings in UI.
- **Metadata** on errors uses `UserInfo` / `UserInfoKey` ([adr/0005-metadata-and-theme-globals.md](./adr/0005-metadata-and-theme-globals.md)).
- SwiftUI presentation maps errors via `DataStatusView` and client-specific messaging — see [DATA_STATUS_COMPONENT.md](./DATA_STATUS_COMPONENT.md).

Do not introduce a second general-purpose error struct in other domains; extend `AppError` or host-specific `AppErrorProtocol` types.

## Related

- [COMPONENT_INDEX.md](./COMPONENT_INDEX.md) — `AppError` row