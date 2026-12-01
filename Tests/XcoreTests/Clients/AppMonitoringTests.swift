//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

import Testing
@testable import Xcore

struct AppMonitoringTests {
    @Test
    func forwardsSigninToInjectedClient() {
        let userId = LockIsolated<String?>(nil)

        withDependencies {
            $0.appMonitoring = AppMonitoring(
                configure: {},
                setCollectionEnabled: { _ in },
                signin: { userId.setValue($0) },
                signout: {},
                log: { _, _, _, _ in },
                trace: { NoopAppTraceReporting(operationName: $0) }
            )
        } operation: {
            @Dependency(\.appMonitoring) var appMonitoring
            appMonitoring.signin("user-1")
        }

        #expect(userId.value == "user-1")
    }
}