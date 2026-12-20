//
//  RecentlyViewedCategoriesView.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 06.07.25.
//

import GRDB
import SwiftUI
import os.log

struct RecentlyViewedCategoriesView: View {
    @State private var categories: [CategoryInfo]?
    @State private var observationTask: Task<Void, Never>?

    @Environment(\.appDatabase) private var appDatabase
    @Namespace private var namespace

    private func removeFromHistory(_ item: CategoryInfo) {
        do {
            try withAnimation {
                try appDatabase.removeFromHistory(item.itemInteraction)
                categories?.removeAll { $0.id == item.id }
            }

        } catch {
            logger.error("Failed to remove category from history \(error)")
        }
    }

    var body: some View {
        ScrollView(.vertical) {
            if let categories {
                if categories.isEmpty {
                    ContentUnavailableView(
                        "No recently viewed categories",
                        image: "photo.stack",
                        description: Text("You will find a history of your previously viewed categories here.")
                    )
                } else {
                    LazyVStack(spacing: 20) {
                        ForEach(categories) { categoryInfo in
                            CategoryTeaser(categoryInfo: categoryInfo)
                                .frame(height: 185)
                                .transition(.blurReplace)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        removeFromHistory(categoryInfo)
                                    } label: {
                                        Label("Remove from History", systemImage: "clock.badge.xmark")
                                    }
                                }
                        }
                    }
                    .containerShape(.rect(cornerRadius: 16))
                    .compositingGroup()
                    .scenePadding()
                    .safeAreaPadding(.trailing)
                    .shadow(color: .black.opacity(0.15), radius: 10)
                }
            }
        }
        .swipeActionsContainer()
        .navigationTitle("Recently Viewed")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            guard observationTask == nil else { return }

            observationTask?.cancel()
            observationTask = Task<Void, Never> {
                do {
                    categories = try appDatabase.fetchRecentlyViewedCategoryInfos(order: .desc)
                } catch {
                    logger.error("Failed to observe categoryInfos \(error)")
                }
            }
        }
    }
}

#Preview {
    RecentlyViewedCategoriesView()
}
