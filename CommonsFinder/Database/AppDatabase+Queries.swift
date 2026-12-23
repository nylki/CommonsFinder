//
//  AppDatabase+Queries.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 11.08.25.
//

import Combine
import Foundation
import GRDB
import GRDBQuery
import os.log

// MARK: - Queries

/// A @Query request that observes all drafts in the database
struct AllMultiDraftsRequest: ValueObservationQueryable {
    static var defaultValue: [MultiDraftInfo] { [] }

    func fetch(_ db: Database) throws -> [MultiDraftInfo] {
        do {
            return
                try MultiDraftInfo
                .all()
                .order(MultiDraft.Columns.addedDate.desc)
                .fetchAll(db)
        } catch {
            logger.error("Failed to fetch all multiDrafts from db \(error)!")
            assertionFailure("Failed to decode multiDrafts, migration issue?: \(error)")
            return []
        }
    }
}

/// A @Query request that observes all drafts in the database
struct AllSingleDraftsRequest: ValueObservationQueryable {
    static var defaultValue: [MediaFileDraft] { [] }

    func fetch(_ db: Database) throws -> [MediaFileDraft] {
        do {
            return
                try MediaFileDraft
                .filter { $0.multiDraftId == nil }
                .order(MediaFileDraft.Columns.addedDate.desc)
                .fetchAll(db)
        } catch {
            logger.error("Failed to fetch all draft files from db \(error)!")
            assertionFailure("Failed to decode drafts, migration issue?: \(error)")
            return []
        }
    }
}

/// A @Query request that observes all uploads by username in the database
struct AllUploadsRequest: ValueObservationQueryable {
    var username: String = ""
    let limit: Int?
    static var defaultValue: [MediaFileInfo] { [] }

    func fetch(_ db: Database) throws -> [MediaFileInfo] {
        do {
            var request =
                MediaFileInfo.all()
                .filter(MediaFile.Columns.username == username)
                .order(MediaFile.Columns.uploadDate.desc)

            if let limit {
                request = request.limit(limit)
            }

            return try request.fetchAll(db)

        } catch {
            logger.error("Failed to fetch all uploaded files from db \(error)!")
            return []
        }
    }
}


struct MediaFilesByIDRequest: ValueObservationQueryable {
    let ids: [MediaFile.ID]
    static var defaultValue: [MediaFileInfo] { [] }

    func fetch(_ db: Database) throws -> [MediaFileInfo] {
        try MediaFileInfo.fetchAll(db: db, ids: ids)
    }
}

/// A @Query request that observes all media items in the database
struct AllRecentlyViewedMediaFileRequest: ValueObservationQueryable {
    let order: AppDatabase.BasicOrdering
    let limit: Int?
    let searchText: String

    static var defaultValue: [MediaFileInfo] { [] }

    func fetch(_ db: Database) throws -> [MediaFileInfo] {
        let viewed = MediaFile.itemInteraction.filter(ItemInteraction.Columns.lastViewed != nil)
        var request =
            switch order {
            case .asc: MediaFile.including(required: viewed.order(\.lastViewed.asc))
            case .desc: MediaFile.including(required: viewed.order(\.lastViewed.desc))
            }

        if !searchText.isEmpty {
            request = request.filter(
                sql: "mediaFile.rowid IN (SELECT mediaFile_ft.rowid FROM mediaFile_ft WHERE mediaFile_ft MATCH ?)",
                arguments: [FTS5Pattern(matchingAllPrefixesIn: searchText)]
            )
        }

        if let limit {
            request = request.limit(limit)
        }

        return
            try request
            .asRequest(of: MediaFileInfo.self)
            .fetchAll(db)
    }
}


/// A @Query request that observes all wiki items in the database
struct AllRecentlyViewedWikiItemsRequest: ValueObservationQueryable {
    let limit: Int?
    static var defaultValue: [CategoryInfo] { [] }

    func fetch(_ db: Database) throws -> [CategoryInfo] {
        var request =
            Category
            .including(required: Category.itemInteraction.filter(ItemInteraction.Columns.lastViewed != nil).order(\.lastViewed.desc))


        if let limit {
            request = request.limit(limit)
        }

        return
            try request
            .asRequest(of: CategoryInfo.self)
            .fetchAll(db)
    }
}

/// A @Query request that observes all bookmarked media items in the database
struct AllBookmarksFileRequest: ValueObservationQueryable {
    static var defaultValue: [MediaFileInfo] { [] }
    let order: AppDatabase.BasicOrdering
    let limit: Int?
    let searchText: String


    func fetch(_ db: Database) throws -> [MediaFileInfo] {
        var request =
            switch order {
            case .asc:
                MediaFile.including(
                    required: MediaFile.itemInteraction.filter { $0.bookmarked != nil }.order(\.bookmarked.asc)
                )
            case .desc:
                MediaFile.including(
                    required: MediaFile.itemInteraction.filter { $0.bookmarked != nil }.order(\.bookmarked.desc))
            }

        if !searchText.isEmpty {
            request = request.filter(
                sql: "mediaFile.rowid IN (SELECT mediaFile_ft.rowid FROM mediaFile_ft WHERE mediaFile_ft MATCH ?)",
                arguments: [FTS5Pattern(matchingAllPrefixesIn: searchText)]
            )
        }

        if let limit {
            request = request.limit(limit)
        }

        return
            try request
            .asRequest(of: MediaFileInfo.self)
            .fetchAll(db)
    }
}

/// A @Query request that observes all bookmarked wiki items in the database
struct AllBookmarksWikiItemRequest: ValueObservationQueryable {
    let limit: Int?
    static var defaultValue: [CategoryInfo] { [] }

    func fetch(_ db: Database) throws -> [CategoryInfo] {
        var request =
            Category
            .all()
            .includeInteractionsWithBookmarks()

        if let limit {
            request = request.limit(limit)
        }

        return try request.fetchAll(db)
    }
}

nonisolated extension QueryInterfaceRequest<Category> {
    func includeInteractionsWithBookmarks() -> QueryInterfaceRequest<CategoryInfo> {
        Category
            .including(
                required: Category
                    .itemInteraction
                    .filter { $0.bookmarked != nil }
                    .order(\.bookmarked.desc)
            )
            .asRequest(of: CategoryInfo.self)
    }
}


/// A @Query request that observes a single media item in the database
struct MediaFileRequest: ValueObservationQueryable {
    let id: String
    static var defaultValue: MediaFile? { nil }

    func fetch(_ db: Database) throws -> MediaFile? {
        try MediaFile
            .fetchOne(db, id: id)
    }
}
