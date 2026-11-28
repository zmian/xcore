//
// Xcore
// Copyright © 2022 Xcore
// MIT license, see LICENSE file for details
//

import SwiftUI
import StoreKit

extension RequestReviewClient {
    /// Returns the live variant of `RequestReviewClient`.
    public static var live: Self {
        .init {
            Task { @MainActor in
                guard FeatureFlag.reviewPromptEnabled else {
                    return
                }

                EnvironmentValues().requestReview()
            }
        }
    }
}