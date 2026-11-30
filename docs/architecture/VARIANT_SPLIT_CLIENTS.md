# Variant file split (`+Noop` / `+Unimplemented`)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for dependency clients whose **noop** and **unimplemented** variants live in dedicated files beside `+Live.swift` (large closure surface). Enforced by `VARIANT_SPLIT_CLIENTS` in `audit_dependency_layout.sh`.

**Total: 1** (must match [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md))

| Folder | Files | Key |
| --- | --- | --- |
| `PushNotificationsClient/` | `PushNotificationsClient.swift`, `PushNotificationResponseSnapshot.swift` (ADR 0012 **T-555**), `+Live.swift`, `+Noop.swift`, `+Unimplemented.swift` | `pushNotifications` |

## Rules

1. Do not add a second folder with both `*+Noop.swift` and `*+Unimplemented.swift` without updating **Total: 1**, `VARIANT_SPLIT_CLIENTS` in the audit script, and this table.
2. Other subfolder clients keep `noop` / `unimplemented` in the main `*Client.swift` (ADR 0002).
3. Tests: [DEPENDENCY_CLIENT_TESTS.md](./DEPENDENCY_CLIENT_TESTS.md) (`PushNotificationsClientTests`).

## Related

- [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md) — Optional per-variant file split
- [adr/0002-dependency-client-template.md](./adr/0002-dependency-client-template.md)