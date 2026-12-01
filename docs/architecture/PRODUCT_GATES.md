# Product gates (pending confirmation)

Central index for architecture work that needs product input before code removal or behavior change. Agents may expand audits/docs independently; **do not** close a gate without updating this file and the linked SSOT.  
Placement router (non-gate doc work): [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md).  
`@unchecked Sendable` budget **8** (**T-439** **2+5+1**): [UNCHECKED_SENDABLE_ROADMAP.md](./UNCHECKED_SENDABLE_ROADMAP.md); some gates block reductions without product sign-off.

Pending gate **documentation** meshes **closed T-587–T-588** (**T-589** umbrella; index/layer/topic routers **T-590–T-594**; **T-446** routing **T-492**). macOS proof **`22860fdc`** ([run 46519577933](https://github.com/zmian/xcore/actions/runs/46519577933)). Code removal / default changes still need product sign-off below.

| ID | Topic | SSOT | Status |
| --- | --- | --- | --- |
| P-002 | Remove `Date.LegacyFormatStyle` | [DATE_LEGACY_FORMAT.md](./DATE_LEGACY_FORMAT.md) | Pending — **legacy API removal** only; **E-009** class **E-009e** (**T-658**); production `Cache<…>` **0** (**T-652** / **T-654**); budget **8** SSOT **T-585** … **T-660**; doc mesh **T-587** (**T-439** **2+5+1**) |
| P-003 | `AppPhaseClient` `testValue` / `previewValue` `.live` | [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) | Pending — dependency defaults only (`AppPhase` plain `Sendable`, **T-550**); doc mesh **T-588** |
| P-004 | Host-owned `UNUserNotificationCenter` delegate | [PUSH_NOTIFICATIONS_CLIENT.md](./PUSH_NOTIFICATIONS_CLIENT.md) | Pending — drop `LivePushNotificationsCenterDelegate` per [adr/0013](./adr/0013-host-notification-center-delegate.md) (**T-672**); migration [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md) (**T-685**; package prep **T-700**); **8→7** rank **1** |
| P-005 | Address search without `MKLocalSearchCompleter` | [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) | Pending — drop `LiveAddressSearchCompleterDelegate` per [adr/0014](./adr/0014-address-search-without-completer.md) (**T-676**); migration [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md) (**T-686**; mapper **T-702**); **8→7** rank **2**; **E-014** |

## Resolved gates

| ID | Resolution | SSOT |
| --- | --- | --- |
| P-001 | `AddressSearchClient` → struct client (T-107) | [ADDRESS_SEARCH_CLIENT.md](./ADDRESS_SEARCH_CLIENT.md) |

## Enforcement

`audit_product_gates.sh` verifies this index matches the SSOT files referenced above (**T-587** / **T-588**). macOS CI holds for Sendable reductions: [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) ([adr/0009-unchecked-sendable-ci-holds.md](./adr/0009-unchecked-sendable-ci-holds.md); **T-446** mesh **T-490**).