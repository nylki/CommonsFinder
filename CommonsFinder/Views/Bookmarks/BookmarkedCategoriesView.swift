//
//  BookmarkedCategoriesView.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 24.06.25.
//


import GRDBQuery
import SwiftUI
import os.log

struct BookmarkedCategoriesView: View {
    @Query(AllBookmarksWikiItemRequest(limit: nil)) private var categoryInfos

    @Namespace private var namespace
    @Environment(\.appDatabase) private var appDatabase

    private func removeBookmark(from item: CategoryInfo) {
        _ = try? appDatabase.updateBookmark(item, bookmark: false)
    }

    var body: some View {
        if categoryInfos.isEmpty {
            BookmarksUnavailableView()
        } else {
            ScrollView(.vertical) {
                LazyVStack(spacing: 20) {
                    ForEach(categoryInfos) { categoryInfo in
                        CategoryTeaser(categoryInfo: categoryInfo)
                            .transition(.blurReplace)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    removeBookmark(from: categoryInfo)
                                } label: {
                                    Label("Remove", systemImage: "bookmark.slash")
                                }
                            }                    }
                }
                .containerShape(.rect(cornerRadius: 16))
                .compositingGroup()
                .scenePadding()
                .shadow(color: .black.opacity(0.15), radius: 10)
            }
            .swipeActionsContainer()
            .navigationTitle("Bookmarks")
            .navigationBarTitleDisplayMode(.inline)
            .animation(.default, value: categoryInfos)
        }

    }
}

#Preview(traits: .previewEnvironment) {
    BookmarkedCategoriesView()
}
