# Legacy `*Client` dependency folder names

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). New dependency **subfolders** should use short domain names (`SessionCounter/`, `RequestReview/`). Two legacy folders retain a `Client` suffix; do not add a third without updating this doc and `LEGACY_CLIENT_SUFFIX_FOLDERS` in `audit_dependency_layout.sh` (T-189).

**Total: 2**

| Folder | Key |
| --- | --- |
| `AudioPlayerClient/` | `audioPlayer` |
| `PushNotificationsClient/` | `pushNotifications` (`+Live` + [VARIANT_SPLIT_CLIENTS.md](./VARIANT_SPLIT_CLIENTS.md)) |

## Enforcement

- `audit_dependency_layout.sh` — forbids new `*Client` subfolder names outside this allowlist.
- [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md) — folder naming note.