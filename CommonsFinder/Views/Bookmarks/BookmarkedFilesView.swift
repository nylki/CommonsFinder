//
//  BookmarkedFilesView.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 17.06.25.
//

import Algorithms
import GRDB
import GRDBQuery
import SwiftUI
import os.log

struct BookmarkedFilesView: View {
    @State private var mediaFileInfos: [MediaFileInfo] = []
    @State private var observationTask: Task<Void, Never>?
    @State private var order: SearchOrder = .newest
    @State private var searchText = ""
    @State private var isSearchPresented = false

    @Environment(\.appDatabase) private var appDatabase

    @State private var containerWidth = 0.0

    private func removeBookmark(from item: MediaFileInfo) {
        _ = try? appDatabase.updateBookmark(item, bookmark: false)
    }

    var body: some View {

        ScrollView(.vertical) {
            if mediaFileInfos.isEmpty, searchText.isEmpty {
                BookmarksUnavailableView()
            } else if mediaFileInfos.isEmpty, !searchText.isEmpty {
                ContentUnavailableView.search(text: searchText)
            } else {
                LazyVStack(spacing: 20) {
                    ForEach(mediaFileInfos) { mediaFileInfo in
                        MediaFileListItem(mediaFileInfo: mediaFileInfo, containerWidth: containerWidth)
                            .transition(.blurReplace)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    removeBookmark(from: mediaFileInfo)
                                } label: {
                                    Label("Remove", systemImage: "bookmark.slash")
                                }
                            }
                    }
                }
                .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { newValue in
                    containerWidth = newValue
                }
                .compositingGroup()
                .scenePadding()
                .safeAreaPadding(.trailing)
                .shadow(color: .black.opacity(0.15), radius: 10)
            }
        }
        .animation(.default, value: mediaFileInfos)
        .swipeActionsContainer()
        .navigationTitle("Bookmarks")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $searchText, isPresented: $isSearchPresented)
        .searchPresentationToolbarBehavior(.avoidHidingContent)
        .toolbar {
            ToolbarItem {
                SearchOrderButton(searchOrder: $order, possibleCases: [.newest, .oldest])
            }
            ToolbarItem {
                Button("Search", systemImage: "magnifyingglass") {
                    isSearchPresented = true
                }
            }
        }
        .onChange(of: (searchText + order.rawValue), initial: true) { oldValue, newValue in
            guard observationTask == nil || (newValue != oldValue) else {
                return
            }


            observationTask?.cancel()
            observationTask = Task<Void, Never> {
                let observation =
                    ValueObservation.tracking { [searchText, order] db in
                        try AllBookmarksFileRequest(
                            order: order == .newest ? .desc : .asc,
                            limit: nil,
                            searchText: searchText
                        )
                        .fetch(db)
                    }
                    .removeDuplicates()

                do {
                    for try await refreshedMediaFileInfos in observation.values(in: appDatabase.reader) {
                        try Task.checkCancellation()
                        mediaFileInfos = refreshedMediaFileInfos
                    }
                } catch {
                    logger.error("Failed to fetch reciently viewed media \(error)")
                }
            }
        }
    }
}

#Preview {
    BookmarkedFilesView()
}
