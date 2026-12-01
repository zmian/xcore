//
// Xcore
// Copyright © 2021 Xcore
// MIT license, see LICENSE file for details
//

#if canImport(UserNotifications)
import Foundation

extension PushNotificationsClient {
    /// Returns the noop variant of `PushNotificationsClient`.
    public static var noop: Self {
        .init(
            authorizationStatus: { .notDetermined },
            events: { AsyncStream<Event>.never },
            register: {},
            unregister: {},
            openAppSettings: {},
            finishOpenedAppFromNotificationResponse: {},
            deliverOpenedAppFromNotification: { _ in },
            registerOpenedNotificationResponseCompletion: { _ in }
        )
    }
}
#endif
