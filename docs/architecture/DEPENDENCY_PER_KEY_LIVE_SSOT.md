# Dependency per-key live SSOT (index)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Before editing a subfolder `+Live` client, open its per-key doc (not only [DEPENDENCY_LIVE_WIRING.md](./DEPENDENCY_LIVE_WIRING.md)). Push **P-004** closed **T-717** (host-only live).

## Subfolder `+Live` keys (6)

| Key | Per-key SSOT | Notes |
| --- | --- | --- |
| `addressSearch` | [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) | Nested `Client/`; `+LiveDelegate` **T-597**; **P-005** + [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md) (**T-686**); `from(completions:)` **T-702**; mappers **T-728** / **T-734**; prep **T-733** / `addressSearchRequest` **T-737**; `@unchecked` **T-422** |
| `audioPlayer` | [AUDIO_PLAYER_CLIENT.md](./AUDIO_PLAYER_CLIENT.md) | E-007 + E-011 **closed T-627**; `+LiveEngine` **T-611**; plain `Sendable` engine |
| `hapticFeedback` | [HAPTIC_FEEDBACK_CLIENT.md](./HAPTIC_FEEDBACK_CLIENT.md) | E-013; impact styles **T-498** |
| `pushNotifications` | [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) | Host-only **T-717** / **P-004**; `PushNotificationCenterRouting` **T-673**; [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md) (**T-685**); T-276 engine; **0** `@unchecked` |
| `requestReview` | [REQUEST_REVIEW_CLIENT.md](./REQUEST_REVIEW_CLIENT.md) | Enable gate on `+Live`; visit gate on [SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md) |
| `sessionCounter` | [SESSION_COUNTER_CLIENT.md](./SESSION_COUNTER_CLIENT.md) · [SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md) | E-007; `+LiveEngine` **T-612**; Pond SSOT **T-502**; engine calls `incrementAndRequestReviewIfNeeded` only (**T-520**); Pond review tests **T-507** / **T-517** / **T-521**; `@Suite(.serialized)` **T-523** |

## Related shapes (not separate `+Live` files)

| Key / pattern | Doc |
| --- | --- |
| `appPhase` | [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) · [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) |
| Root inline `live` (4 keys) | [ROOT_DEPENDENCY_CLIENTS.md](./ROOT_DEPENDENCY_CLIENTS.md) |
| Host-wired | [HOST_WIRED_DEPENDENCY_CLIENTS.md](./HOST_WIRED_DEPENDENCY_CLIENTS.md) |
| Stateless pattern | [STATELESS_LIVE_DEPENDENCY_CLIENTS.md](./STATELESS_LIVE_DEPENDENCY_CLIENTS.md) |
| `@unchecked` sites (delegates **2**; **T-422**) | [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) |

Registry: [DEPENDENCY_REGISTRY.md](./DEPENDENCY_REGISTRY.md). Enforced by `audit_dependency_per_key_live_ssot.sh` (**T-513**).