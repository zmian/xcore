//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

#if canImport(UserNotifications)
import SwiftUI
import UserNotifications

extension PushNotificationsClient {
    /// Returns the live variant of `PushNotificationsClient`.
    public static var live: Self {
        live(configuration: .packageDelegate)
    }

    /// Returns a live client with optional center-delegate wiring (**P-004**).
    public static func live(configuration: LiveConfiguration) -> Self {
        let client = LivePushNotificationsClient(configuration: configuration)

        return .init(
            authorizationStatus: client.authorizationStatus,
            events: client.stream.eraseToAsyncSequence,
            register: client.register,
            unregister: client.unregister,
            openAppSettings: client.openAppSettings,
            finishOpenedAppFromNotificationResponse: client.finishOpenedAppFromNotificationResponse,
            deliverOpenedAppFromNotification: client.deliverOpenedAppFromNotification,
            registerOpenedNotificationResponseCompletion: client.registerOpenedNotificationResponseCompletion
        )
    }
}

// MARK: - Implementation

private final class LivePushNotificationsClient: Sendable {
    typealias Event = PushNotificationsClient.Event
    typealias AuthorizationStatus = PushNotificationsClient.AuthorizationStatus

    private var center: UNUserNotificationCenter { .current() }
    fileprivate let stream = AsyncPassthroughStream<Event>()
    private let centerDelegate: LivePushNotificationsCenterDelegate?
    private let hostOpenedResponseCompletion = LockIsolated<(@Sendable () -> Void)?>(nil)
    private let notificationTask = LockIsolated<Task<Void, Never>?>(nil)
    private let currentAuthorizationStatus = LockIsolated(AuthorizationStatus.notDetermined)

    init(configuration: PushNotificationsClient.LiveConfiguration = .packageDelegate) {
        if configuration.assignsNotificationCenterDelegate {
            let centerDelegate = LivePushNotificationsCenterDelegate(stream: stream)
            self.centerDelegate = centerDelegate
            centerDelegate.openedFromNotification = { [weak self] snapshot in
                self?.deliverOpenedAppFromNotification(snapshot: snapshot)
            }
            UNUserNotificationCenter.current().delegate = centerDelegate
        } else {
            self.centerDelegate = nil
        }
        addObserver()
    }

    deinit {
        notificationTask.withValue { $0?.cancel() }
    }

    private func addObserver() {
        notificationTask.setValue(Task {
            // On foreground, get authorization status in case user goes into the System
            // Settings and toggled the notifications settings.
            for await _ in NotificationCenter.async(UIApplication.willEnterForegroundNotification) {
                // Get the latest authorization status so that `events` stream can receives
                // the latest authorization status after the app enters foreground (If user
                // toggles the notification settings in the system Settings.app).
                _ = await authorizationStatus()
            }
        })
    }

    @Sendable
    func authorizationStatus() async -> AuthorizationStatus {
        let settings = await center.notificationSettings()

        let status: AuthorizationStatus

        switch settings.authorizationStatus {
            case .notDetermined:
                status = .notDetermined
            case .denied:
                status = .denied
            case .authorized, .provisional, .ephemeral:
                status = .authorized
            @unknown default:
                status = .notDetermined
        }

        // Send the status updates to the events stream if it's different than the last
        // one.
        let changed = currentAuthorizationStatus.withValue { last in
            guard status != last else { return false }
            last = status
            return true
        }

        if changed {
            stream.send(.changedAuthorization(status: status))
        }

        return status
    }

    @Sendable
    func register() async {
        switch await authorizationStatus() {
            case .notDetermined:
                do {
                    let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])

                    if granted {
                        registerForRemoteNotifications(true)
                    }

                    stream.send(.requestedAuthorization(.success(granted)))
                } catch {
                    stream.send(.requestedAuthorization(.failure(error as NSError)))
                }

                // Get the latest authorization status so that `events` stream can receives
                // the latest authorization status after the register call.
                _ = await authorizationStatus()
            case .authorized:
                registerForRemoteNotifications(true)
            case .denied:
                openAppSettings()
        }
    }

    @Sendable
    func unregister() {
        registerForRemoteNotifications(false)
        stream.send(.unregistered)
    }

    @Sendable
    func openAppSettings() {
        Task { @MainActor in
            @Dependency(\.openURL) var openURL
            await openURL(.notificationSettings)
        }
    }

    @Sendable
    func deliverOpenedAppFromNotification(snapshot: PushNotificationResponseSnapshot) {
        stream.send(.openedAppFromNotification(snapshot: snapshot))
    }

    @Sendable
    func registerOpenedNotificationResponseCompletion(_ completion: @escaping @Sendable () -> Void) {
        hostOpenedResponseCompletion.setValue(completion)
    }

    @Sendable
    func finishOpenedAppFromNotificationResponse() {
        if let completion = hostOpenedResponseCompletion.withValue({
            let stored = $0
            $0 = nil
            return stored
        }) {
            completion()
        } else {
            centerDelegate?.finishOpenedNotificationResponse()
        }
    }

    private func registerForRemoteNotifications(_ register: Bool) {
        Task { @MainActor in
            if register {
                UIApplication.sharedOrNil?.registerForRemoteNotifications()
            } else {
                UIApplication.sharedOrNil?.unregisterForRemoteNotifications()
            }
        }
    }
}
#endif