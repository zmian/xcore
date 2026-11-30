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
        let client = LivePushNotificationsClient()

        return .init(
            authorizationStatus: client.authorizationStatus,
            events: client.stream.eraseToAsyncSequence,
            register: client.register,
            unregister: client.unregister,
            openAppSettings: client.openAppSettings,
            finishOpenedAppFromNotificationResponse: client.finishOpenedAppFromNotificationResponse
        )
    }
}

// MARK: - Center delegate

private final class LivePushNotificationsCenterDelegate: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    typealias Event = PushNotificationsClient.Event

    fileprivate let stream: AsyncPassthroughStream<Event>
    @Dependency(\.appPhase) private var appPhase
    fileprivate var openedFromNotification: (
        PushNotificationResponseSnapshot,
        @escaping @Sendable () -> Void
    ) -> Void = { _, finish in finish() }

    init(stream: AsyncPassthroughStream<Event>) {
        self.stream = stream
        super.init()
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let snapshot = PushNotificationResponseSnapshot(response: response)
        openedFromNotification(snapshot, completionHandler)
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        let userInfo = notification.request.content.userInfo
        appPhase.send(.remoteNotificationReceived(
            userInfoJSON: AppPhaseRemoteNotificationPayload.jsonData(from: userInfo)
        ))
        completionHandler([.banner])
    }
}

// MARK: - Implementation

private final class LivePushNotificationsClient: Sendable {
    typealias Event = PushNotificationsClient.Event
    typealias AuthorizationStatus = PushNotificationsClient.AuthorizationStatus

    private var center: UNUserNotificationCenter { .current() }
    fileprivate let stream = AsyncPassthroughStream<Event>()
    private let centerDelegate: LivePushNotificationsCenterDelegate
    private let notificationTask = LockIsolated<Task<Void, Never>?>(nil)
    private let currentAuthorizationStatus = LockIsolated(AuthorizationStatus.notDetermined)
    private let openedNotificationCompletion = LockIsolated<(() -> Void)?>(nil)

    init() {
        centerDelegate = LivePushNotificationsCenterDelegate(stream: stream)
        centerDelegate.openedFromNotification = { [stream, openedNotificationCompletion] snapshot, completion in
            openedNotificationCompletion.setValue(completion)
            stream.send(.openedAppFromNotification(snapshot: snapshot))
        }
        UNUserNotificationCenter.current().delegate = centerDelegate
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
    func finishOpenedAppFromNotificationResponse() {
        openedNotificationCompletion.withValue { handler in
            handler?()
            handler = nil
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