//
// Xcore
// Copyright © 2026 Xcore
// MIT license, see LICENSE file for details
//

#if canImport(Combine)
import Combine
import Testing
@testable import Xcore

private enum EventsClientTestEvent: Sendable, Equatable {
    case tick
}

struct EventsClientTests {
    @Test
    func liveSendReceiveRoundTrip() {
        let received = LockIsolated<EventsClientTestEvent?>(nil)
        let client = EventsClient<EventsClientTestEvent>.live
        let cancellable = client.receive.sink { received.setValue($0) }

        client.send(.tick)

        #expect(received.value == .tick)
        _ = cancellable
    }
}
#endif