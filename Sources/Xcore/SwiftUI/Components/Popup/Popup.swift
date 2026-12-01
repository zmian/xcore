//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import SwiftUI

// MARK: - Namespace

public enum Popup {}

// MARK: - Dismiss Methods

extension Popup {
    public struct DismissMethods: OptionSet, Hashable, Sendable {
        public let rawValue: Int

        public init(rawValue: Int) {
            self.rawValue = rawValue
        }

        /// Tap on popup to dismiss.
        public static let tapInside = Self(rawValue: 1 << 0)

        /// Tap outside of the popup content to dismiss.
        public static let tapOutside = Self(rawValue: 1 << 1)

        /// Adds an "x" button that user can tap to dismiss popup.
        public static let xmark = Self(rawValue: 1 << 2)
    }
}

// MARK: - Transition

extension Popup {
    /// A `Sendable` description of the popup content transition.
    public enum Transition: Hashable, Sendable {
        /// Scale and fade the popup.
        case scaleOpacity(scale: CGFloat)

        /// Slide the popup in from an edge and fade.
        case moveOpacity(edge: Edge)

        /// The SwiftUI transition applied at presentation time.
        public var anyTransition: AnyTransition {
            switch self {
            case let .scaleOpacity(scale):
                .scale(scale: scale)
                    .combined(with: .opacity)
            case let .moveOpacity(edge):
                .move(edge: edge)
                    .combined(with: .opacity)
            }
        }
    }
}

// MARK: - Style

extension Popup {
    /// A structure representing the style of a popup.
    public struct Style: Hashable, Sendable {
        /// The alignment of the popup inside the resulting view. Alignment applies if
        /// the popup is smaller than the size given by the resulting frame.
        public let alignment: Alignment

        /// The animation applied to all animatable values to the popup content.
        public let animation: Animation

        /// The transition to associates with the popup.
        public let transition: Transition

        /// The style of the presenting window.
        public let windowStyle: WindowStyle

        /// A property indicating whether which view edges expands out of its safe area.
        ///
        /// The default value is `[]`.
        public let ignoresSafeAreaEdges: Edge.Set

        /// A Boolean property indicating whether to enable full screen dimmed
        /// background behind the popup content.
        public let allowDimming: Bool

        /// A property indicating whether to automatically dismiss the popup after given
        /// duration has passed.
        public let dismissAfter: Duration?

        /// Creates a popup style.
        ///
        /// - Parameters:
        ///   - alignment: The alignment of the popup inside the resulting view.
        ///     Alignment applies if the popup is smaller than the size given by the
        ///     resulting frame.
        ///   - animation: The animation applied to all animatable values to the popup
        ///     content.
        ///   - transition: The transition to associates with the popup.
        ///   - windowStyle: The style of the presenting window.
        ///   - allowDimming: A Boolean value indicating whether to enable full screen
        ///     dimmed background behind the popup content.
        ///   - dismissAfter: A property indicating whether the popup is automatically
        ///     dismissed after the given duration.
        public init(
            alignment: Alignment,
            animation: Animation,
            transition: Transition,
            windowStyle: WindowStyle = .init(label: "Popup Window"),
            ignoresSafeAreaEdges: Edge.Set = [],
            allowDimming: Bool = true,
            dismissAfter: Duration? = nil
        ) {
            self.alignment = alignment
            self.animation = animation
            self.transition = transition
            self.windowStyle = windowStyle
            self.ignoresSafeAreaEdges = ignoresSafeAreaEdges
            self.allowDimming = allowDimming
            self.dismissAfter = dismissAfter
        }
    }
}

// MARK: - Equatable

extension Popup.Style {
    public static func ==(lhs: Self, rhs: Self) -> Bool {
        lhs.alignment == rhs.alignment &&
        lhs.animation == rhs.animation &&
        lhs.windowStyle == rhs.windowStyle &&
        lhs.ignoresSafeAreaEdges == rhs.ignoresSafeAreaEdges &&
        lhs.allowDimming == rhs.allowDimming &&
        lhs.transition == rhs.transition &&
        lhs.dismissAfter == rhs.dismissAfter
    }
}

// MARK: - Hashable

extension Popup.Style {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(String(reflecting: alignment))
        hasher.combine(String(reflecting: animation))
        hasher.combine(transition)
        hasher.combine(windowStyle)
        hasher.combine(String(reflecting: ignoresSafeAreaEdges))
        hasher.combine(allowDimming)
        hasher.combine(dismissAfter)
    }
}

// MARK: - Style: Built-in

extension Popup.Style {
    /// A style that scale and fades in the popup from the center of the screen.
    public static let alert = Self(
        alignment: .center,
        animation: .spring,
        transition: .scaleOpacity(scale: 1.1)
    )

    /// A style that moves the popup in from the top edge of the screen.
    public static var toast: Self {
        toast()
    }

    /// A style that moves the popup in from the specified edge of the screen.
    public static func toast(edge: Edge = .top, dismissAfter duration: Duration = .seconds(2)) -> Self {
        .init(
            alignment: edge == .top ? .top : .bottom,
            animation: .spring(response: 0.6),
            transition: .moveOpacity(edge: edge),
            windowStyle: .init(label: "Toast Window", isKey: false),
            allowDimming: false,
            dismissAfter: duration
        )
    }
}
