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
    @State private var isDeleteHistoryConfirmationPresented = false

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
                                        Label(.removeFromHistory, systemImage: "clock.badge.xmark")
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
        .navigationTitle(.recentlyViewed)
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
        .toolbar {
            ToolbarItem(placement: .destructiveAction) {
                Button("Clear History", systemImage: "trash", role: .destructive) {
                    isDeleteHistoryConfirmationPresented = true
                }
                .confirmationDialog("Clear the history of recently viewed categories?", isPresented: $isDeleteHistoryConfirmationPresented, titleVisibility: .visible) {
                    Button(role: .destructive) {
                        try? appDatabase.removeAllCategoriesFromHistory()
                    }
                }
            }
            .visibilityPriority(.high)

        }
    }
}

#Preview(traits: .previewEnvironment) {
    NavigationStack {
        RecentlyViewedCategoriesView()
    }
}
