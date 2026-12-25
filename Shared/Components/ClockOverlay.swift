//
// Swiftfin is subject to the terms of the Mozilla Public
// License, v2.0. If a copy of the MPL was not distributed with this
// file, you can obtain one at https://mozilla.org/MPL/2.0/.
//
// Copyright (c) 2026 Jellyfin & Jellyfin Contributors
//

import SwiftUI

/// The current time, updated every minute, in the user's 12/24-hour format.
struct ClockView: View {

    @ContentBuilder
    var body: some View {
        TimelineView(.everyMinute) { context in
            Text(context.date, format: .dateTime.hour().minute())
                .font(.callout)
                .fontWeight(.semibold)
                .monospacedDigit()
                .foregroundStyle(.primary)
                .shadow(color: .black.opacity(0.6), radius: 4)
        }
        .accessibilityHidden(true)
    }
}

extension View {

    /// Shows the time in the top trailing corner.
    @ContentBuilder
    func clockOverlay(isVisible: Bool = true) -> some View {
        overlay(alignment: .topTrailing) {
            if isVisible {
                ClockView()
                    .allowsHitTesting(false)
            }
        }
    }
}
