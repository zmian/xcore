# Theme component (SwiftUI layout)

Router: [LAYOUT_INDEXES.md](./LAYOUT_INDEXES.md). SSOT for `SwiftUI/Components/Theme/` — environment-driven layout defaults (T-308). Numeric scale is frozen in [SPACING_SCALE.md](./SPACING_SCALE.md) (ADR 0005).

| Artifact | Role |
| --- | --- |
| `Theme/Theme.swift` | `@Environment(\.theme)` defaults (`cornerRadius`, spacing, insets) |
| `Swift/Constants.swift` | Frozen `CGFloat.s1`…`s8`; forwarders (`AppConstants.cornerRadius`, etc.) |
| `Tests/.../ThemeLayoutTests.swift` | Layout metrics; parallel CI uses scale tokens |

## Rules

- **Canonical layout** lives on `Theme`; `AppConstants` and `CGFloat` forwarders are compatibility only (`audit_layout_ssot.sh`).
- **Frozen scale** `s1`…`s8` — do not add ad hoc magic numbers in components; extend scale via product decision + `audit_spacing_scale.sh`.
- **Parallel CI:** `ThemeLayoutTests` resets theme spacing to `.s5`/`.s3` — [TEST_CI_POLICY.md](./TEST_CI_POLICY.md) (`audit_theme_test_isolation.sh`).

## Related

- [SWIFTUI_COMPONENT_INDEX.md](./SWIFTUI_COMPONENT_INDEX.md) — `Theme` domain row
- [SPACING_SCALE.md](./SPACING_SCALE.md) · [adr/0005-metadata-and-theme-globals.md](./adr/0005-metadata-and-theme-globals.md)