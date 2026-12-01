//
// Xcore
// Copyright © 2014 Xcore
// MIT license, see LICENSE file for details
//

import SwiftUI

#warning("TODO: Switch docs to DocC")
#warning("TODO: Add watchOS support")

@main
struct XcoreApp: App {
    #if os(iOS)
    @UIApplicationDelegateAdaptor(ExampleAppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    #endif

    init() {
        #if os(iOS)
        prepareDependencies {
            $0.pushNotifications = .live(configuration: .hostDelegate)
        }
        #endif
        SwizzleManager.start()
        Theme.start()
        Font.configureDefaultAppTypeface()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                #if os(iOS)
                .onChange(of: scenePhase) { _, phase in
                    appDelegate.forwardScenePhase(phase)
                }
                #endif
        }
    }
}
