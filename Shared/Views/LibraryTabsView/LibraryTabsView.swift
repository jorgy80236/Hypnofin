//
// Swiftfin is subject to the terms of the Mozilla Public
// License, v2.0. If a copy of the MPL was not distributed with this
// file, you can obtain one at https://mozilla.org/MPL/2.0/.
//
// Copyright (c) 2026 Jellyfin & Jellyfin Contributors
//

import JellyfinAPI
import SwiftUI

#if os(tvOS)

/// A Movies or TV library with Recommended / Library / Collections / Genres tabs across the top.
struct LibraryTabsView: View {

    enum Section: String, CaseIterable, Identifiable {

        case recommended
        case library
        case collections
        case genres

        var id: String { rawValue }

        var displayTitle: String {
            switch self {
            case .recommended: L10n.recommended
            case .library: L10n.library
            case .collections: L10n.collections
            case .genres: L10n.genres
            }
        }
    }

    /// The library, or nil for the sidebar Movies / TV Shows tabs.
    private let library: BaseItemDto?
    private let title: String
    private let itemTypes: [BaseItemKind]
    private let staticFilters: ItemFilterCollection

    @State
    private var selection: Section = .library

    @FocusState
    private var focusedSection: Section?

    /// For a library opened from Media.
    init(library: BaseItemDto) {
        self.library = library
        self.title = library.displayTitle
        self.itemTypes = library.supportedItemTypes
        self.staticFilters = .default
    }

    /// For the sidebar tabs, which span every library of a type.
    init(title: String, itemTypes: [BaseItemKind]) {
        self.library = nil
        self.title = title
        self.itemTypes = itemTypes
        self.staticFilters = .init(itemTypes: itemTypes)
    }

    /// Whether a library should get the tabs.
    static func supports(_ item: BaseItemDto) -> Bool {
        guard !item.isFolderCollection else { return false }

        return item.collectionType == .movies || item.collectionType == .tvshows
    }

    @ContentBuilder
    private var sectionBar: some View {
        HStack(spacing: 50) {
            ForEach(Section.allCases) { section in
                Button {
                    selection = section
                } label: {
                    SectionLabel(
                        title: section.displayTitle,
                        isSelected: selection == section,
                        isFocused: focusedSection == section
                    )
                }
                .buttonStyle(.plain)
                .focused($focusedSection, equals: section)
            }

            Spacer()
        }
        .focusSection()
        .edgePadding(.horizontal)
        .padding(.bottom, 20)
    }

    @ContentBuilder
    private var content: some View {
        switch selection {
        case .recommended:
            ContentGroupView(
                provider: LibraryRecommendedContentGroupProvider(library: library, itemTypes: itemTypes)
            )

        case .library:
            if let library {
                PagingLibraryView(library: ItemLibrary(parent: library, filters: .default), waitsForInitialFocus: false)
            } else {
                PagingLibraryView(
                    library: ItemLibrary(parent: BaseItemDto(name: title), staticFilters: staticFilters),
                    waitsForInitialFocus: false
                )
            }

        case .collections:
            PagingLibraryView(library: LibraryCollectionsLibrary(parentID: library?.id), waitsForInitialFocus: false)

        case .genres:
            PagingLibraryView(library: LibraryGenresLibrary(parentID: library?.id, itemTypes: itemTypes), waitsForInitialFocus: false)
                .onAppear {
                    LibraryGenreContext.library = library
                    LibraryGenreContext.itemTypes = itemTypes
                    LibraryGenreContext.isActive = true
                }
                .onDisappear {
                    LibraryGenreContext.isActive = false
                }
        }
    }

    @ContentBuilder
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionBar

            content
                .id(selection)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .focusSection()
                // The tab row is the title; grids sit below it rather than under it.
                .removingViewContext(.isTabRoot)
                .environment(\.hidesPagingLibraryTitle, true)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct SectionLabel: View {

    let title: String
    let isSelected: Bool
    let isFocused: Bool

    @ContentBuilder
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.title3)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundStyle(isFocused || isSelected ? .primary : .secondary)
                .scaleEffect(isFocused ? 1.08 : 1)

            Capsule()
                .fill(isSelected ? Color.primary : Color.clear)
                .frame(width: 50, height: 4)
        }
        .animation(.easeInOut(duration: 0.15), value: isFocused)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}
#endif
