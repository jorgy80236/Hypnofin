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

/// Set while a library's Genres tab is showing, so picking a genre opens
/// that library filtered to the genre instead of the (empty) generic genre page.
@MainActor
enum LibraryGenreContext {

    static var isActive = false
    static var library: BaseItemDto?
    static var itemTypes: [BaseItemKind] = []
}

// Libraries scoped to one parent library, used by the library tabs.
// `parentID` is nil for the sidebar Movies / TV Shows tabs, which span all libraries.

/// Continue watching, limited to one library.
struct LibraryResumeLibrary: BaseItemKindLibrary {

    let parentID: String?
    let libraryItemTypes: [BaseItemKind]
    let parent: TitledLibraryParent

    init(parentID: String?, itemTypes: [BaseItemKind]) {
        self.parentID = parentID
        // Series libraries resume episodes.
        self.libraryItemTypes = itemTypes.contains(.series) ? [.episode] : itemTypes
        self.parent = .init(displayTitle: L10n.continueWatching, id: "library-resume-\(parentID ?? itemTypes.map(\.rawValue).joined())")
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
        parameters.includeItemTypes = libraryItemTypes
        parameters.limit = pageState.pageSize
        parameters.mediaTypes = [.video]
        parameters.parentID = parentID
        parameters.startIndex = pageState.pageOffset
        parameters.userID = pageState.userSession.user.id

        let request = Paths.getResumeItems(parameters: parameters)
        let response = try await pageState.userSession.client.send(request)

        return try pageState.items(from: response)
    }

    func includes(_ element: ItemEntry, environment: Empty) -> Bool {
        element.item.confirmedUserData?.matches([.isResumable]) != false
    }
}

/// Next up episodes, limited to one library.
struct LibraryNextUpLibrary: BaseItemKindLibrary {

    let parentID: String?
    let libraryItemTypes: [BaseItemKind] = [.episode]
    let parent: TitledLibraryParent

    init(parentID: String?) {
        self.parentID = parentID
        self.parent = .init(displayTitle: L10n.nextUp, id: "library-next-up-\(parentID ?? "all")")
    }

    func shouldRefreshForUserDataChange(environment: Empty) -> Bool {
        true
    }

    func retrievePage(
        environment: Empty,
        pageState: LibraryPageState
    ) async throws -> [ItemPatch] {
        var parameters = Paths.GetNextUpParameters()
        parameters.enableRewatching = Defaults[.Customization.Home.resumeNextUp]
        parameters.enableUserData = true
        parameters.fields = PosterSubtitleField.itemFields
        parameters.limit = pageState.pageSize
        parameters.parentID = parentID
        parameters.startIndex = pageState.pageOffset

        let maxNextUp = Defaults[.Customization.Home.maxNextUp]
        if maxNextUp > 0 {
            parameters.nextUpDateCutoff = Date.now.addingTimeInterval(-maxNextUp)
        }

        let request = Paths.getNextUp(parameters: parameters)
        let response = try await pageState.userSession.client.send(request)

        return try pageState.items(from: response)
    }
}

/// Collections (box sets) that contain items from one library.
struct LibraryCollectionsLibrary: BaseItemKindLibrary {

    let parentID: String?
    let libraryItemTypes: [BaseItemKind] = [.boxSet]
    let parent: TitledLibraryParent

    init(parentID: String?) {
        self.parentID = parentID
        self.parent = .init(displayTitle: L10n.collections, id: "library-collections-\(parentID ?? "all")")
    }

    func retrievePage(
        environment: Empty,
        pageState: LibraryPageState
    ) async throws -> [ItemPatch] {
        var parameters = Paths.GetItemsParameters()
        parameters.enableUserData = true
        parameters.fields = PosterSubtitleField.itemFields
        parameters.includeItemTypes = [.boxSet]
        parameters.isRecursive = true
        parameters.limit = pageState.pageSize
        parameters.parentID = parentID
        parameters.sortBy = [.sortName]
        parameters.sortOrder = [.ascending]
        parameters.startIndex = pageState.pageOffset
        parameters.userID = pageState.userSession.user.id

        let request = Paths.getItems(parameters: parameters)
        let response = try await pageState.userSession.client.send(request)

        return try pageState.items(from: response)
    }
}

/// Genres used by one library.
struct LibraryGenresLibrary: BaseItemKindLibrary {

    let parentID: String?
    let itemTypes: [BaseItemKind]
    let libraryItemTypes: [BaseItemKind] = [.genre]
    let parent: TitledLibraryParent

    init(parentID: String?, itemTypes: [BaseItemKind]) {
        self.parentID = parentID
        self.itemTypes = itemTypes
        self.parent = .init(displayTitle: L10n.genres, id: "library-genres-\(parentID ?? itemTypes.map(\.rawValue).joined())")
    }

    func retrievePage(
        environment: Empty,
        pageState: LibraryPageState
    ) async throws -> [ItemPatch] {
        var parameters = Paths.GetGenresParameters()
        parameters.includeItemTypes = itemTypes
        parameters.limit = pageState.pageSize
        parameters.parentID = parentID
        parameters.startIndex = pageState.pageOffset
        parameters.userID = pageState.userSession.user.id

        let request = Paths.getGenres(parameters: parameters)
        let response = try await pageState.userSession.client.send(request)

        return try pageState.items(from: response)
    }
}
