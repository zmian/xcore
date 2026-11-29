# SwiftUI root view extensions (routing)

Router: [SWIFTUI_EXTENSIONS_SSOT_MESH.md](./SWIFTUI_EXTENSIONS_SSOT_MESH.md). Catalog of **35** root files under `SwiftUI/Extensions/*.swift` (T-327). New `View+` files must appear here before merge.

## Type extensions

`Alignment+Extensions`, `Binding+Extensions`, `Color+Extensions`, `Font+Extensions`, `Font+VariableFont`, `Image+Extensions`, `Label+Extensions`, `Text+Inits`

## Layout & chrome

`View+Alignment`, `View+Apply`, `View+Border`, `View+CornerRadius`, `View+Frame`, `View+Mask`, `View+ScaleOpacityEffect`, `View+Extensions`

## Presentation & windowing

`View+ContentUnavailable`, `View+OverlayScreen`, `View+PresentationDetents`, `View+PrivacyScreen`, `View+Window`

## Loading & lifecycle

`View+isLoading`, `View+Loader`, `View+OnFirstAppear`, `View+OnLoad`

## Device, safe area, keyboard

`View+DeviceSafeAreaInsets`, `View+DeviceSpecificBottomPadding`, `View+KeyboardSpecificBottomPadding`

## Actions & links

`View+EmbedInButton`, `View+Links`, `View+OnOpenURLAndSessionUnlocked`, `View+Shake`, `View+ShakeEffect`, `View+Symbol`, `View+VisibilityStatus`

## Rules

- One concern per file naming `Type+Concern`; avoid growing `View+Extensions` when a topic warrants its own file.
- Presentation overlays: prefer [POPUP_COMPONENT.md](./POPUP_COMPONENT.md) for alerts/toasts; use `View+OverlayScreen` / `View+PrivacyScreen` for view-level chrome only.

## Related

- [SWIFTUI_EXTENSIONS_INDEX.md](./SWIFTUI_EXTENSIONS_INDEX.md) — live counts
- [THEME_COMPONENT.md](./THEME_COMPONENT.md) — colors/fonts from type extensions