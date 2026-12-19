//
//  TagPickerSuggestionAndSearchSheet.swift
//  CommonsFinder
//
//  Created by Tom on 15.12.26.
//

import GRDBQuery
import OrderedCollections
import SwiftUI
import os.log

private enum SuggestTagSectionType {
    case suggestions
    case bookmarks
    case recentlyViewed
}

struct TagPickerSuggestionAndSearchSheet: View {
    @Binding var tags: [TagItem]
    let analysisInput: FileAnalysis.Input?

    @Environment(FileAnalysis.self) private var fileAnalysis
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appDatabase) private var appDatabase

    @Query(AllRecentlyViewedWikiItemsRequest(limit: 200)) private var recentlyViewedCategories
    @Query(AllBookmarksWikiItemRequest(limit: 200)) private var bookmarkedCategories

    @State private var isSearchPresented = false
    @State private var isSearching = false
    @State private var searchText = ""
    @State private var sheetSegmentSelection: SuggestTagSectionType = .suggestions
    @State private var searchTask: Task<Void, Never>?
    @State private var searchedTags: OrderedSet<TagItem> = []
    @State private var suggestedTags: OrderedSet<TagItem> = []

    @State private var isSuggestedTipPresented = false


    @State private var activeSheetDetent: PresentationDetent = .medium

    private let sheetDetents: Set<PresentationDetent> = [.medium, .fraction(0.8)]

    private func initSuggestedTags(fromCategories suggestedCategories: [Category]) {
        guard suggestedTags.isEmpty else { return }
        let array = suggestedCategories.map { TagItem($0) }
        suggestedTags = .init(array)
    }

    private func add(tag: TagItem) {
        withAnimation {
            tags.insertTagWithUsageAtStart(tag)
        }
    }

    private func remove(id: TagItem.ID) {
        withAnimation {
            tags.removeTag(id: id)
        }
    }

    var pickedIDs: Set<TagItem.ID> {
        Set(tags.filter { !$0.pickedUsages.isEmpty }.map(\.id))
    }

    private func search() {
        searchedTags.removeAll()

        guard !searchText.isEmpty else { return }

        searchTask?.cancel()

        isSearching = true

        searchTask = Task<Void, Never> {
            do {
                try await Task.sleep(for: .milliseconds(300))
                guard !Task.isCancelled else { return }

                let scoredSearchResult =
                    try await DataAccess
                    .searchCategories(for: searchText, referenceCoordinate: analysisInput?.coordinate, appDatabase: appDatabase)


                let sortedCategories =
                    scoredSearchResult
                    .sorted(using: KeyPathComparator(\.score, order: .reverse))
                    .map(\.categoryInfo)


                let existingTagIDs = Set(tags.map(\.id))

                let filteredSearchedTags: [TagItem] =
                    sortedCategories.filter { searchTag in
                        !existingTagIDs.contains(searchTag.id)
                    }
                    .map { TagItem($0.base) }

                guard !Task.isCancelled else { return }
                searchedTags.append(contentsOf: filteredSearchedTags)
                isSearching = false
            } catch is CancellationError {
                // ignore cancel-errors
            } catch URLError.cancelled {
                // ignore cancel-errors
            } catch {
                logger.error("wikidata item (tags) search error \(error)")
                isSearching = false
            }
        }
    }

    var searchTextBinding: Binding<String> {
        .init(
            get: { searchText },
            set: { newValue in
                guard newValue != searchText else { return }
                searchText = newValue
                search()
            })
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {

                if isSearchPresented {
                    searchedSection
                } else {
                    switch sheetSegmentSelection {
                    case .suggestions:
                        suggestionsSection
                    case .bookmarks:
                        bookmarksSection
                    case .recentlyViewed:
                        recentlyViewedSection
                    }
                }
            }

            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {

                    Picker("", selection: $sheetSegmentSelection) {
                        Text("Suggested")
                            .tag(SuggestTagSectionType.suggestions)
                        Text("Bookmarks")
                            .tag(SuggestTagSectionType.bookmarks)
                        Text("Recent")
                            .tag(SuggestTagSectionType.recentlyViewed)
                    }
                    .pickerStyle(.segmented)
                }

                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark", role: .cancel, action: dismiss.callAsFunction)
                }
            }
            .animation(.default, value: isSearchPresented)
            .searchable(text: searchTextBinding, isPresented: $isSearchPresented, prompt: "Search all categories, locations and items")
        }

        .task(id: analysisInput) {
            guard let analysisInput else { return }
            fileAnalysis.startAnalyzingIfNeeded(analysisInput)
        }
        .onChange(of: fileAnalysis.status(for: analysisInput), initial: true) { _, newValue in
            guard suggestedTags.isEmpty else { return }
            if let result = newValue?.result {
                initSuggestedTags(fromCategories: result.nearbyCategories)
            }
        }
        .presentationBackgroundInteraction(.enabled)
        .presentationDetents(sheetDetents, selection: $activeSheetDetent)
        .onChange(of: isSearchPresented) {
            if !isSearchPresented, searchText.isEmpty {
                activeSheetDetent = .medium
            }
        }
        .onChange(of: activeSheetDetent) { oldValue, newValue in
            if isSearchPresented,
                searchText.isEmpty,
                let oldIdx = sheetDetents.firstIndex(of: oldValue),
                let newIdx = sheetDetents.firstIndex(of: newValue),
                oldIdx < newIdx
            {
                isSearchPresented = false
            }
        }
    }

    @ViewBuilder
    private var searchedSection: some View {

        if searchText.isEmpty {
            Color.clear
        } else if isSearching {
            ZStack {
                Color.clear.frame(minWidth: 0, maxWidth: .infinity)
                ProgressView()
                    .progressViewStyle(.circular)
            }
            .padding(.vertical, 50)
        } else if !searchedTags.isEmpty {
            List {
                ForEach(searchedTags) { tag in
                    TagPickerListAddRemoveItem(
                        category: tag.baseItem,
                        isPicked: pickedIDs.contains(tag.id),
                        onAdd: { add(tag: tag) },
                        onRemove: { remove(id: tag.id) }
                    )
                }
            }
        } else {
            ContentUnavailableView.search(text: searchText)
        }
    }

    @ViewBuilder
    private var suggestionsSection: some View {
        List {
            Section {
                if fileAnalysis.status(for: analysisInput) == .analyzing {
                    ProgressView().progressViewStyle(.circular)
                } else if suggestedTags.isEmpty {
                    ContentUnavailableView(
                        "No nearby locations found",
                        systemImage: "location.slash",
                        description: Text("To get suggestions the file must have a accurate location metadata.")
                    )
                }
            }
            .listRowBackground(Color.clear)
            .listRowSpacing(0)

            if !suggestedTags.isEmpty {
                ForEach(suggestedTags) { tag in
                    TagPickerListAddRemoveItem(
                        category: tag.baseItem,
                        isPicked: pickedIDs.contains(tag.id),
                        onAdd: { add(tag: tag) },
                        onRemove: { remove(id: tag.id) }
                    )
                }
            }
        }
    }

    @ViewBuilder
    private var bookmarksSection: some View {
        if bookmarkedCategories.isEmpty {
            ContentUnavailableView(
                "No bookmarks",
                systemImage: "bookmark.slash",
                description: Text("Your bookmarked categories would be shown here. This allows you to easily add frequently used categories.")
            )
        } else {
            List(bookmarkedCategories) { categoryInfo in

                TagPickerListAddRemoveItem(
                    category: categoryInfo.base,
                    isPicked: pickedIDs.contains(categoryInfo.id),
                    onAdd: { add(tag: .init(categoryInfo.base)) },
                    onRemove: { remove(id: categoryInfo.id) }
                )

            }
        }


    }

    @ViewBuilder
    private var recentlyViewedSection: some View {
        if recentlyViewedCategories.isEmpty {
            ContentUnavailableView(
                "No recently viewed categories",
                systemImage: "clock",
                description: Text("Categories you have recently viewed will be shown here.")
            )
        } else {
            List(recentlyViewedCategories) { categoryInfo in
                TagPickerListAddRemoveItem(
                    category: categoryInfo.base,
                    isPicked: pickedIDs.contains(categoryInfo.id),
                    onAdd: { add(tag: .init(categoryInfo.base)) },
                    onRemove: { remove(id: categoryInfo.id) }
                )
            }
        }

    }
}

#Preview(traits: .previewEnvironment) {
    TagPickerSuggestionAndSearchSheet(tags: .constant([.init(.earth, pickedUsages: [.category])]), analysisInput: .fileLocation(.init(latitude: 0, longitude: 0), horizontalError: 5, bearing: 90))
}
