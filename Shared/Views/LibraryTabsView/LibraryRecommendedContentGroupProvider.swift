//
// Swiftfin is subject to the terms of the Mozilla Public
// License, v2.0. If a copy of the MPL was not distributed with this
// file, you can obtain one at https://mozilla.org/MPL/2.0/.
//
// Copyright (c) 2026 Jellyfin & Jellyfin Contributors
//

import Foundation
import JellyfinAPI

/// The rows on a library's Recommended tab.
struct LibraryRecommendedContentGroupProvider: ContentGroupProvider {

    let id: String
    let displayTitle: String = L10n.recommended

    /// The library, or nil for the sidebar tabs that span all libraries.
    let library: BaseItemDto?
    let itemTypes: [BaseItemKind]

    init(library: BaseItemDto?, itemTypes: [BaseItemKind]) {
        self.library = library
        self.itemTypes = itemTypes
        self.id = "library-recommended-\(library?.id ?? itemTypes.map(\.rawValue).joined())"
    }

    func makeGroups(environment: Empty) async throws -> [any ContentGroup] {
        let parentID = library?.id
        var groups: [any ContentGroup] = []

        groups.append(
            PosterGroup(
                id: "\(id)-resume",
                library: LibraryResumeLibrary(parentID: parentID, itemTypes: itemTypes),
                posterDisplayType: .landscape,
                _viewContext: .isInResume
            )
        )

        if itemTypes.contains(.series) {
            groups.append(
                PosterGroup(
                    id: "\(id)-next-up",
                    library: LibraryNextUpLibrary(parentID: parentID),
                    posterDisplayType: .landscape
                )
            )
        }

        if let library, library.id != nil {
            groups.append(
                PosterGroup(
                    id: "\(id)-latest",
                    library: LatestInLibrary(library: library),
                    displayTitle: L10n.recentlyAdded,
                    posterDisplayType: .portrait
                )
            )
        } else {
            groups.append(
                PosterGroup(
                    id: "\(id)-latest",
                    library: ItemLibrary(
                        parent: BaseItemDto(name: L10n.recentlyAdded),
                        filters: .init(
                            itemTypes: itemTypes,
                            sortBy: [.dateCreated],
                            sortOrder: [.descending]
                        )
                    )
                )
            )
        }

        var favoritesParent = library ?? BaseItemDto()
        favoritesParent.name = L10n.favorites

        groups.append(
            PosterGroup(
                id: "\(id)-favorites",
                library: ItemLibrary(
                    parent: favoritesParent,
                    filters: .init(
                        itemTypes: itemTypes,
                        traits: [.isFavorite]
                    )
                ),
                displayTitle: L10n.favorites
            )
        )

        return groups
    }
}
