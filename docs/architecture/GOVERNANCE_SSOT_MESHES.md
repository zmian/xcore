# Governance SSOT meshes (index)

Router: [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md). Entry point for **multi-doc routing tables** agents use after placement (T-315).

| Mesh | Scope | When to read |
| --- | --- | --- |
| [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md) | 14+21+3 component folders → deep docs | New domain folder or `*_COMPONENT.md` |
| [UNCHECKED_SENDABLE_SSOT_MESH.md](./UNCHECKED_SENDABLE_SSOT_MESH.md) | 7 `@unchecked` → layer SSOT (**T-439** **1+5+1**; **T-717**); site budgets **T-422** / **T-425**; per-key delegate mesh **T-578**; spikes **T-400–T-415**; **E-009** **T-658**; **T-660**; **E-002b** **T-643**; gates **T-446**; ADR **0012** **closed T-546–T-563** | Sendable / concurrency edit |
| [PRODUCT_GATES.md](./PRODUCT_GATES.md) | **P-002**–**P-005**; **P-002** **T-585**; **P-003** **T-588**; **P-004**/**P-005** **T-672**/**T-676**; mesh **T-589**; **T-439** (**T-446**) | Removal or default changes blocked by product |
| [COMPOSITE_SSOT_MESH.md](./COMPOSITE_SSOT_MESH.md) · [COMPOSITE_REGISTRATION.md](./COMPOSITE_REGISTRATION.md) | ADR 0004 provider/fetcher dedupe (**T-349–T-354**) | Registration list / composite `init` edit |
| [EVENTS_CLIENT.md](./EVENTS_CLIENT.md) · [APP_PHASE_CLIENT.md](./APP_PHASE_CLIENT.md) | ADR 0002 event hub (`appPhase`); not ADR 0004 lists (**T-381**) | `EventsClient` / lifecycle dependency edit |
| [DEPENDENCY_PER_KEY_LIVE_SSOT.md](./DEPENDENCY_PER_KEY_LIVE_SSOT.md) · [DEPENDENCY_LAYOUT.md](./DEPENDENCY_LAYOUT.md) | Six subfolder `+Live` keys → per-key live docs (**T-513**); E-007 engines in `*+LiveEngine.swift` (**T-611**–**T-614**); platform delegates in `*+LiveDelegate.swift` (**T-597**–**T-604**; ADR **0010**); Pond review track **closed T-520**–**T-534** ([SESSION_COUNTER_POND_STORAGE.md](./SESSION_COUNTER_POND_STORAGE.md); supplemental **T-532**) | Edit `*+Live.swift`, `*+LiveEngine.swift`, or `*+LiveDelegate.swift` under `Swift/Dependencies/` |
| [DEPENDENCY_UNCHECKED_SENDABLE.md](./DEPENDENCY_UNCHECKED_SENDABLE.md) | 14 keys; **1** dependency `@unchecked` site (**T-422**; **T-717**) | `+Live` or handler edit |
| [DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md](./DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md) | Ranked **7→6** levers (**T-717** closed rank **1**); **E-014** guardrails (**T-669**) | platform delegate redesign |
| [PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md](./PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md) | **P-004** closed (**T-717**); Example `ExampleNotificationCenterDelegate` | host push routing |
| [ADDRESS_SEARCH_OBSERVE_MIGRATION.md](./ADDRESS_SEARCH_OBSERVE_MIGRATION.md) | **P-005** `observe` migration (**T-686**; code prep **T-733**/**T-734**; `addressSearchRequest` **T-737**) | address completer delegate removal |
| [GOVERNANCE_SUMMARY.md](./GOVERNANCE_SUMMARY.md) · [UNCHECKED_SENDABLE_CI_EVIDENCE.md](./UNCHECKED_SENDABLE_CI_EVIDENCE.md) | macOS proof chain — latest green **`15954855`** (**T-764**); authoritative `gh` **success** (**T-752**); [REGISTRY_CATALOG.md](./REGISTRY_CATALOG.md) router (**T-757**) | push batch / recording latest-green |
| [EXTENSION_SSOT_MESHES.md](./EXTENSION_SSOT_MESHES.md) | Swift / SwiftUI / Cocoa extension routing | `View+` or `UI*+` edit |
| [POND_STORAGE.md](./POND_STORAGE.md) | Pond Codable + variant contract (ADR 0011) | `Pond+*.swift` or persistence variant edit |

Placement first: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). Catalog: [REGISTRY_CATALOG.md](./REGISTRY_CATALOG.md).