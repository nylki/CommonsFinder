//
//  RecentlyViewedMediaView.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 21.05.25.
//

import Algorithms
import GRDB
import SwiftUI
import os.log

struct RecentlyViewedMediaView: View {
    @State private var mediaFileInfos: [MediaFileInfo] = []
    @State private var observationTask: Task<Void, Never>?
    @State private var order: SearchOrder = .newest
    @State private var searchText = ""
    @State private var isSearchPresented = false
    @State private var containerWidth = 0.0

    @Environment(\.appDatabase) private var appDatabase

    private func removeFromHistory(_ item: MediaFileInfo) {
        withAnimation {
            try? appDatabase.removeFromHistory(item.itemInteraction)
        }
    }

    var body: some View {
        ScrollView(.vertical) {
            if mediaFileInfos.isEmpty, searchText.isEmpty {
                ContentUnavailableView(
                    "No recently viewed images",
                    systemImage: "photo.stack",
                    description: Text("You will find a history of your previously viewed images here.")
                )
            } else if mediaFileInfos.isEmpty, !searchText.isEmpty {
                ContentUnavailableView.search(text: searchText)
            } else {
                LazyVStack(spacing: 20) {
                    ForEach(mediaFileInfos) { mediaFileInfo in
                        MediaFileListItem(mediaFileInfo: mediaFileInfo, containerWidth: containerWidth)
                            .transition(.blurReplace)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    removeFromHistory(mediaFileInfo)
                                } label: {
                                    Label("Remove from History", systemImage: "clock.badge.xmark")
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
        .swipeActionsContainer()
        .navigationTitle("Recently Viewed")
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

            let originalIDs: [String]

            do {
                let initialFetchedResults = try appDatabase.fetchRecentlyViewedMediaFileInfos(
                    order: order == .newest ? .desc : .asc,
                    limit: nil,
                    searchText: searchText
                )

                originalIDs = initialFetchedResults.map(\.id)
                mediaFileInfos = initialFetchedResults
            } catch {
                logger.error("Failed to fetch reciently viewed media \(error)")
                return

            }

            // NOTE: The observation is mainly to observe for bookmark toggling.
            // IMPORTANT: we want retain the orginal order, and not cause layout shifts if the original order would changes.
            // thats why we fetch by IDs in the observation, not the original request itself!
            observationTask?.cancel()
            observationTask = Task<Void, Never> {
                let observation =
                    ValueObservation
                    .tracking { [originalIDs] db in try MediaFilesByIDRequest(ids: originalIDs).fetch(db) }
                    .removeDuplicates()

                do {
                    for try await refreshedMediaFileInfos in observation.values(in: appDatabase.reader) {
                        try Task.checkCancellation()
                        let grouped = refreshedMediaFileInfos.grouped(by: \.id)
                        mediaFileInfos =
                            originalIDs.compactMap { id in
                                grouped[id]?.first
                            }
                            .filter { $0.lastViewed != nil }
                    }
                } catch {
                    logger.error("Failed to fetch reciently viewed media \(error)")
                }
            }
        }
    }

}

#Preview(traits: .previewEnvironment) {
    Color.clear.fullScreenCover(isPresented: .constant(true)) {
        NavigationStack {
            RecentlyViewedMediaView()
        }
    }
}
