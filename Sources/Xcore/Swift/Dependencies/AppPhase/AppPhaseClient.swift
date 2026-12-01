//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

import SwiftUI

/// An indication of a app’s operational state.
public enum AppPhase: Sendable, Hashable, CustomStringConvertible {
    /// Event invoked when the launch process is almost done and the app is almost
    /// ready to run.
    ///
    /// See documentation for [more info].
    ///
    /// - Parameter options: A dictionary indicating the reason the app was launched
    ///   (if any). The contents of this dictionary may be empty in situations where
    ///   the user launched the app directly. For information about the possible
    ///   keys in this dictionary and how to handle them, see
    ///   [UIApplication.LaunchOptionsKey].
    ///
    /// [more info]: https://developer.apple.com/documentation/uikit/uiapplicationdelegate/1622921-application
    /// [UIApplication.LaunchOptionsKey]: https://developer.apple.com/documentation/uikit/uiapplication/launchoptionskey
    /// `Sendable` JSON snapshot (``AppPhaseLaunchOptionsPayload``); decode with ``AppPhase/launchOptions``.
    case launched(launchOptionsJSON: Data?)

    // MARK: - Responding to App Life-Cycle Events

    /// Event invoked when the scene is in the foreground and interactive.
    ///
    /// An active scene isn’t necessarily front-most. For example, a macOS window
    /// might be active even if it doesn’t currently have focus. Nevertheless, all
    /// scenes should operate normally in this phase.
    ///
    /// An app or custom scene in this phase contains at least one active scene
    /// instance.
    ///
    /// See documentation for [more info].
    ///
    /// [more info]: https://developer.apple.com/documentation/swiftui/scenephase/active
    case active

    /// Event invoked when the scene is in the foreground but should pause its work.
    ///
    /// A scene in this phase doesn’t receive events and should pause timers and
    /// free any unnecessary resources. The scene might be completely hidden in the
    /// user interface or otherwise unavailable to the user. In macOS, scenes only
    /// pass through this phase temporarily on their way to the `background` phase.
    ///
    /// An app or custom scene in this phase contains no scene instances in the
    /// `active` phase.
    ///
    /// See documentation for [more info].
    ///
    /// [more info]: https://developer.apple.com/documentation/swiftui/scenephase/inactive
    case inactive

    /// Event invoked when the scene isn’t currently visible in the UI.
    ///
    /// Do as little as possible in a scene that’s in the background phase. The
    /// background phase can precede termination, so do any cleanup work immediately
    /// upon entering this state. For example, close any open files and network
    /// connections. However, a scene can also return to the `active` phase from the
    /// background.
    ///
    /// Expect an app that enters the background phase to terminate.
    ///
    /// See documentation for [more info].
    ///
    /// [more info]: https://developer.apple.com/documentation/swiftui/scenephase/background
    case background

    /// Event invoked when the app is about to enter the foreground.
    ///
    /// See documentation for [more info].
    ///
    /// [more info]: https://developer.apple.com/documentation/uikit/uiapplicationdelegate/1623076-applicationwillenterforeground
    case willEnterForeground

    /// Event invoked when the app is about to terminate.
    ///
    /// See documentation for [more info].
    ///
    /// [more info]: https://developer.apple.com/documentation/uikit/uiapplicationdelegate/1623111-applicationwillterminate
    case willTerminate

    /// Event invoked when the app receives a memory warning from the system.
    ///
    /// See documentation for [more info].
    ///
    /// [more info]: https://developer.apple.com/documentation/uikit/uiapplicationdelegate/1623063-applicationdidreceivememorywarni
    case memoryWarning

    /// Event invoked when there is a significant change in the time.
    ///
    /// Examples of significant time changes include the arrival of midnight, an
    /// update of the time by a carrier, and the change to daylight savings time.
    ///
    /// See documentation for [more info].
    ///
    /// [more info]: https://developer.apple.com/documentation/uikit/uiapplicationdelegate/1622992-applicationsignificanttimechange
    case significantTimeChange

    /// Event invoked when the protected files are available.
    ///
    /// See documentation for [more info].
    ///
    /// [more info]: https://developer.apple.com/documentation/uikit/uiapplicationdelegate/1623044-applicationprotecteddatadidbecom
    case protectedDataDidBecomeAvailable

    // MARK: - Handling Remote Notification Registration

    /// Event invoked when the app successfully registered with Apple Push
    /// Notification service (APNs) or when APNs cannot successfully complete the
    /// registration process.
    ///
    /// See documentation for more info [here] [and here].
    ///
    /// - Parameters:
    ///   - result: Result of the response from system on success returns
    ///     token; otherwise, the error. This result contains the following values:
    ///     - Data: A globally unique token that identifies this device to APNs.
    ///       Send this token to the server that you use to generate remote
    ///       notifications. Your server must pass this token unmodified back to
    ///       APNs when sending those remote notifications.
    ///
    ///       APNs device tokens are of variable length. Do not hard-code their
    ///       size.
    ///     - Error: An error object that encapsulates information why registration
    ///       did not succeed. The app can choose to display this information to the
    ///       user.
    ///
    /// [here]: https://developer.apple.com/documentation/uikit/uiapplicationdelegate/1622958-application
    /// [and here]: https://developer.apple.com/documentation/uikit/uiapplicationdelegate/1622962-application
    case remoteNotificationsRegistered(Result<Data, AppPhaseRemoteNotificationRegistrationFailure>)

    /// Event invoked when a remote notification arrived that indicates there is
    /// data to be fetched.
    ///
    /// This event is invoked everytime device receives a payload regardless of app
    /// being in background or foreground.
    ///
    /// See documentation for [more info].
    ///
    /// [more info]: https://developer.apple.com/documentation/uikit/uiapplicationdelegate/1623013-application
    ///
    /// Payload is a `Sendable` JSON snapshot (``AppPhaseRemoteNotificationPayload``); decode with
    /// ``AppPhase/remoteNotificationUserInfo`` on receive.
    case remoteNotificationReceived(userInfoJSON: Data)

    // MARK: - Opening a URL-Specified Resource

    /// Event invoked asking the app to open a resource specified by a URL, and
    /// provides a dictionary of launch options.
    ///
    /// See documentation for [more info].
    ///
    /// - Parameters:
    ///   - url: The URL resource to open. This resource can be a network resource
    ///     or a file. For information about the Apple-registered URL schemes, see
    ///     ``Apple URL Scheme Reference``.
    ///   - options: A dictionary of URL handling options.
    ///
    /// [more info]: https://developer.apple.com/documentation/uikit/uiapplicationdelegate/1623112-application
    /// `Sendable` JSON snapshot for options (``AppPhaseOpenURLOptionsPayload``); decode with ``AppPhase/openURLOptions``.
    case openURL(URL, optionsJSON: Data)

    // MARK: - Continuing User Activity and Handling Quick Actions

    /// Event invoked when the data for continuing an activity is available.
    ///
    /// See documentation for [more info].
    ///
    /// - Parameters:
    ///   - userActivity: The activity object containing the data associated with
    ///     the task the user was performing. Use the data to continue the user's
    ///     activity in your iOS app.
    ///   - restorationHandler: A block to execute if your app creates objects to
    ///     perform the task the user was performing. Calling this block is optional
    ///     and you can copy this block and call it at a later time. When calling a
    ///     saved copy of the block, you must call it from the app’s main thread.
    ///     This block has no return value and takes the following parameter:
    ///     - restorableObjects: An array of objects that conform to
    ///       ``UIUserActivityRestoring`` that represent the objects you created or
    ///       fetched in order to perform the operation. The system calls the
    ///       ``restoreUserActivityState(_:)`` method of each object in the array to
    ///       give it a chance to perform the operation.
    ///
    /// [more info]:https://developer.apple.com/documentation/uikit/uiapplicationdelegate/1623072-application
    ///
    /// `UIApplicationDelegate` restoration handlers are **not** on the event bus — override
    /// ``PhaseForwarderAppDelegate/handleContinueUserActivityRestoration(userActivity:restorationHandler:)``.
    case continueUserActivity(AppPhaseUserActivitySnapshot)
}

// MARK: - Dependency

/// Provides functionality for sending and receiving events for app’s operational state.
///
/// Wire UIKit lifecycle into the hub with ``PhaseForwarderAppDelegate`` (canonical integration guide).
/// Sendable payload levers: `docs/architecture/adr/0012-sendable-event-payloads.md`.
public typealias AppPhaseClient = EventsClient<AppPhase>

extension DependencyValues {
    private enum AppPhaseClientKey: DependencyKey {
        static let liveValue: AppPhaseClient = .live
        static let testValue: AppPhaseClient = .live
        static let previewValue: AppPhaseClient = .live
    }

    /// Provides functionality for sending and receiving events for app’s
    /// operational state.
    public var appPhase: AppPhaseClient {
        get { self[AppPhaseClientKey.self] }
        set { self[AppPhaseClientKey.self] = newValue }
    }
}
