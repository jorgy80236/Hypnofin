//
// Swiftfin is subject to the terms of the Mozilla Public
// License, v2.0. If a copy of the MPL was not distributed with this
// file, you can obtain one at https://mozilla.org/MPL/2.0/.
//
// Copyright (c) 2026 Jellyfin & Jellyfin Contributors
//

import Defaults
import SwiftUI

struct FilterBarModifier: ViewModifier {

    @AdaptiveLayout
    private var viewLayout

    @Default(.Customization.Library.letterPickerOrientation)
    private var letterPickerOrientation

    @FocusState
    private var focusedFilter: FilterTrack.FocusTarget?

    let types: [ItemFilterType]
    let viewModel: FilterViewModel

    private var edge: HorizontalEdge {
        letterPickerOrientation == .trailing ? .leading : .trailing
    }

    private var filterDiameter: CGFloat {
        FilterTrack.metrics(for: viewLayout).minimumHeight
    }

    @ContentBuilder
    private var filters: some View {
        let availableTypes = viewModel.availableFilterTypes(from: types)

        // A row across the top, under the title. Buttons widen to show their
        // label when focused.
        HStack(spacing: 20) {
            FilterTrack(
                focus: $focusedFilter,
                types: availableTypes,
                viewModel: viewModel,
                iconEdge: .leading,
                style: .compact
            )

            Spacer(minLength: 0)
        }
        .frame(height: filterDiameter)
        .coordinatedFocusScope(
            $focusedFilter,
            values: availableTypes.map(FilterTrack.FocusTarget.filter)
                .appending(.options, if: viewModel.hasFilterOptions)
        )
    }

    @ContentBuilder
    func body(content: Content) -> some View {
        if types.isEmpty {
            content
        } else {
            content
                .focusSection()
                .safeAreaInset(edge: .top, alignment: .leading, spacing: 0) {
                    filters
                        .coordinatedFocus(.secondary)
                        .focusSection()
                        .padding(.horizontal, viewLayout.itemSpacing)
                        .padding(.vertical, viewLayout.itemSpacing / 2)
                }
        }
    }
}
