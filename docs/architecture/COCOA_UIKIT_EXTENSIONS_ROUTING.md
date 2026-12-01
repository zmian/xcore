# Cocoa root UIKit extensions (routing)

Router: [COCOA_EXTENSIONS_SSOT_MESH.md](./COCOA_EXTENSIONS_SSOT_MESH.md). Catalog of **23** root files under `Cocoa/Extensions/*.swift` (T-328).

## WebKit

`WKWebView+Extensions`, `WKWebsiteDataStore+Extensions`

## Media & animation

`AVFoundation+Extensions`, `CoreAnimation+Extensions`

## App & system

`UIApplication+Extensions`, `UIWindow+Extensions`, `UIResponder+Extensions`, `NotificationCenter+Extensions`, `FileManager+Extensions`, `NSObject+Extensions`, `NSAttributedString+Extensions`

## Navigation chrome

`UINavigationBar+Extensions`, `UINavigationController+Extensions`, `UITabBar+Extensions`, `UITabBarController+Extensions`, `UIViewController+Extensions`, `UIBarButtonItem+Extensions`

## Views & assets

`UIView+Extensions`, `UIImageView+Extensions`, `UILabel+Extensions`, `UITextView+Extensions`, `UIColor+Extensions`, `UIImage+Extensions`

## Rules

- UIKit surface-area extensions stay here; image pipeline composites live under [UIImage_COMPONENT.md](./UIImage_COMPONENT.md).
- New cross-layer UI from Cocoa must respect [LAYER_IMPORTS.md](./LAYER_IMPORTS.md).

## Related

- [COCOA_EXTENSIONS_INDEX.md](./COCOA_EXTENSIONS_INDEX.md)