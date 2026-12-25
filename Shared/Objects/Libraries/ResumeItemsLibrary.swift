//
// Swiftfin is subject to the terms of the Mozilla Public
// License, v2.0. If a copy of the MPL was not distributed with this
// file, you can obtain one at https://mozilla.org/MPL/2.0/.
//
// Copyright (c) 2026 Jellyfin & Jellyfin Contributors
//

import Defaults
import Foundation
import JellyfinAPI

struct ResumeItemsLibrary: BaseItemKindLibrary {

    let mediaTypes: [MediaType]
    /// Also include Next Up episodes after the resumable items, as one row.
    let includesNextUp: Bool
    let parent: TitledLibraryParent

    var libraryItemTypes: [BaseItemKind] {
        mediaTypes.flatMap(\.supportedLibraryItemTypes)
    }

    /// The combined row is fetched in one go.
    var hasNextPage: Bool {
        !includesNextUp
    }

    init(mediaTypes: [MediaType] = [.video], includesNextUp: Bool = false) {
        self.mediaTypes = mediaTypes
        self.includesNextUp = includesNextUp
        self.parent = .init(
            displayTitle: L10n.continue,
            id: includesNextUp ? "continue-watching-next-up" : "continue-watching"
        )
    }

    func shouldRefreshForUserDataChange(environment: Empty) -> Bool {
        true
    }

    func retrievePage(
        environment: Empty,
        pageState: LibraryPageState
    ) async throws -> [ItemPatch] {
        var parameters = Paths.GetResumeItemsParameters()
        parameters.enableUserData = true
        parameters.fields = PosterSubtitleField.itemFields
        parameters.limit = pageState.pageSize
        parameters.mediaTypes = mediaTypes
        parameters.startIndex = pageState.pageOffset
        parameters.userID = pageState.userSession.user.id

        if includesNextUp {
            guard pageState.pageOffset == 0 else { return [] }

            parameters.limit = 50
            parameters.startIndex = 0
        }

        let request = Paths.getResumeItems(parameters: parameters)
        let response = try await pageState.userSession.client.send(request)
        let resumeItems = try pageState.items(from: response)

        guard includesNextUp else { return resumeItems }

        // Next Up, skipping shows that already have an episode in progress.
        var nextUpParameters = Paths.GetNextUpParameters()
        nextUpParameters.enableRewatching = Defaults[.Customization.Home.resumeNextUp]
        nextUpParameters.enableUserData = true
        nextUpParameters.fields = PosterSubtitleField.itemFields
        nextUpParameters.limit = 50

        let maxNextUp = Defaults[.Customization.Home.maxNextUp]
        if maxNextUp > 0 {
            nextUpParameters.nextUpDateCutoff = Date.now.addingTimeInterval(-maxNextUp)
        }

        let nextUpRequest = Paths.getNextUp(parameters: nextUpParameters)
        let nextUpResponse = try await pageState.userSession.client.send(nextUpRequest)
        let nextUpItems = try pageState.items(from: nextUpResponse)

        let resumeIDs = Set(resumeItems.compactMap(\.value.id))
        let resumeSeriesIDs = Set(resumeItems.compactMap(\.value.seriesID))

        let extraItems = nextUpItems.filter { patch in
            guard let id = patch.value.id, !resumeIDs.contains(id) else { return false }
            guard let seriesID = patch.value.seriesID else { return true }

            return !resumeSeriesIDs.contains(seriesID)
        }

        return resumeItems + extraItems
    }

    func includes(_ element: ItemEntry, environment: Empty) -> Bool {
        if element.item.confirmedUserData?.matches([.isResumable]) != false {
            return true
        }

        // Next Up episodes aren't resumable, but stay until watched.
        return includesNextUp && element.item.confirmedUserData?.matches([.isPlayed]) != true
    }
}

private extension MediaType {

    var supportedLibraryItemTypes: [BaseItemKind] {
        switch self {
        case .audio:
            [.audio, .musicAlbum]
        case .video:
            [.episode, .movie, .video]
        case .book:
            [.book]
        case .photo:
            [.photo]
        case .unknown:
            []
        }
    }
}
