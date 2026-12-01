//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

import Testing
@testable import Xcore

struct AppStatusClientTests {
    @Test
    func changeSessionForwardsToInjectedClosure() {
        let captured = LockIsolated<AppStatus.SessionState?>(nil)

        withDependencies {
            $0.appStatus = AppStatusClient(
                receive: .constant(.session(.signedOut)),
                sessionState: .constant(.signedOut),
                evaluate: {},
                changeSessionTo: { captured.setValue($0) },
                systemForceRefresh: {}
            )
        } operation: {
            @Dependency(\.appStatus) var appStatus
            appStatus.changeSession(to: .unlocked)
        }

        #expect(captured.value == .unlocked)
    }
}