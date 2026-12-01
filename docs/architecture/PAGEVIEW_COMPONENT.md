# PageView component (SwiftUI)

Router: [COMPONENT_DOMAIN_SSOT_MESH.md](./COMPONENT_DOMAIN_SSOT_MESH.md). SSOT for `SwiftUI/Components/PageView/` — paging and story UI (T-322).

| Artifact | Role |
| --- | --- |
| `StoryView/StoryView.swift` | Horizontal story pager + timer |
| `StoryView/StoryTimer.swift` | Auto-advance timing |
| `StoryView/StoryEnvironmentValues.swift` | Domain-local `@Entry` keys (tint, insets) |

## Rules

- Story-specific environment keys live in **`StoryEnvironmentValues.swift`** — same pattern as [LIST_COMPONENT.md](./LIST_COMPONENT.md) / [DEVICE_COMPONENT.md](./DEVICE_COMPONENT.md), not the package hub unless reused broadly ([ENVIRONMENT_COMPONENT.md](./ENVIRONMENT_COMPONENT.md)).
- Progress indicator insets should align with [THEME_COMPONENT.md](./THEME_COMPONENT.md) spacing when not using story defaults.

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `PageView` row