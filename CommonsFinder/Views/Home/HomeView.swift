//
//  HomeView.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 24.09.24.
//

import GRDBQuery
import Nuke
import NukeUI
import SwiftUI
import TipKit

struct HomeView: View {
    @Environment(Navigation.self) private var navigation
    @Environment(AccountModel.self) private var account

    @Query(AllSingleDraftsRequest()) private var drafts
    @Query(AllMultiDraftsRequest()) private var multiDrafts
    @Query(AllRecentlyViewedMediaFileRequest(order: .desc, limit: 50, searchText: "")) private var recentlyViewedFiles
    @Query(AllBookmarksFileRequest(order: .desc, limit: 50, searchText: "")) private var bookmarkedFiles
    @Query(AllRecentlyViewedWikiItemsRequest(limit: 50)) private var recentlyViewedWikiItems
    @Query(AllBookmarksWikiItemRequest(limit: 50)) private var bookmarkedCategories

    var body: some View {

        ScrollView(.vertical) {
            VStack {
                TipView(HomeTip())
                    .padding()

                if !drafts.isEmpty || !multiDrafts.isEmpty {
                    DraftsSection(drafts: drafts, multiDrafts: multiDrafts)
                        .transition(.blurReplace)
                }


                VStack(alignment: .leading, spacing: 25) {
                    if let activerUser = account.activeUser {
                        HorizontalUploadsSection(username: activerUser.username)
                    }

                    if !bookmarkedCategories.isEmpty {
                        HorizontalWikiItemListSection(
                            label: "Bookmarked Categories",
                            destination: .bookmarkedCategories,
                            items: bookmarkedCategories
                        )
                    }

                    if !bookmarkedFiles.isEmpty {
                        HorizontalFileListSection(
                            label: "Bookmarked Images",
                            destination: .bookmarkedMedia,
                            mediaFileInfos: bookmarkedFiles
                        )
                    }

                    if !recentlyViewedWikiItems.isEmpty {
                        HorizontalWikiItemListSection(
                            label: String(localized: .recentlyViewedCategories),
                            destination: .recentlyViewedCategories,
                            items: recentlyViewedWikiItems
                        )
                    }

                    if !recentlyViewedFiles.isEmpty {
                        HorizontalFileListSection(
                            label: String(localized: .recentlyViewedImages),
                            destination: .recentlyViewedMedia,
                            mediaFileInfos: recentlyViewedFiles
                        )
                    }
                }

                // This space-filling clear rect avoids unwanted scale-up
                // animations when the first ScrollView content appears (eg. the Tip)
                Color.clear.scaledToFill()
            }
            .shadow(color: .black.opacity(0.125), radius: 10, y: 7)
            .shadow(color: .black.opacity(0.075), radius: 100, y: 7)
            .padding(.top)
        }
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
        .animation(.default, value: drafts)
        .animation(.default, value: multiDrafts)
        .animation(.default, value: recentlyViewedFiles)
        .animation(.default, value: account.activeUser)
        .toolbar { toolbar }
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.inline)
        //        .toolbar(removing: .title)
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            NavigationLink(value: NavigationStackItem.settings) {
                Label(.settings, systemImage: "person.crop.circle.fill")
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Menu("Add Image", systemImage: "plus") {

                Button {
                    navigation.openNewDraft(options: .init(source: .mediaLibrary))
                } label: {
                    Label("Add from Photos", systemImage: "photo.badge.plus")
                }

                Button {
                    navigation.openNewDraft(options: .init(source: .camera))
                } label: {
                    Label("Take new Photo", systemImage: "camera")
                }

                Button {
                    navigation.openNewDraft(options: .init(source: .files))
                } label: {
                    Label("Add from Files", systemImage: "folder")
                }
            }
        }
    }

}


#Preview(traits: .previewEnvironment) {
    HomeView()
}
