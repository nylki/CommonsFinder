//
//  TagsContainerView.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 29.03.25.
//

import Algorithms
import Foundation
import GRDB
import SwiftUI
import os.log

private struct TagsInfo: Equatable {
    var mixedTags: [CategoryInfo]
    var depictOnlyTags: [CategoryInfo]
    var categoryOnlyTags: [CategoryInfo]

    init() {
        mixedTags = .init()
        depictOnlyTags = .init()
        categoryOnlyTags = .init()
    }
}

struct TagsContainerView: View {
    let commonsCategories: [String]
    let depictIDs: [String]

    @Environment(\.appDatabase) private var appDatabase
    @State private var tagsInfo: TagsInfo?

    var body: some View {

        VStack(alignment: .leading, spacing: 20) {

            Text("Category & Subject")
                .font(.title3.bold())

            if tagsInfo == nil {
                loadingView
            } else if let tagsInfo {
                mainView(tagsInfo: tagsInfo)
            }
        }
        .animation(.default, value: tagsInfo)
        .task(id: [commonsCategories, depictIDs]) {
            do {
                let tags = try await DataAccess.resolveTags(
                    depictWikidataIDs: depictIDs,
                    commonsCategories: commonsCategories,
                    appDatabase: appDatabase
                )

                let ids = tags.compactMap(\.baseItem.id)

                let observation =
                    ValueObservation
                    .tracking { db in try CategoryInfo.fetchAll(db, ids: ids) }
                    .removeDuplicates()

                for try await categoryInfos in observation.values(in: appDatabase.reader) {

                    try Task.checkCancellation()

                    var newTagsInfo = TagsInfo()


                    let byID = categoryInfos.grouped(by: \.base.id)
                    // NOTE: we want to retain the original order, so loop by resolved Tags
                    for tag in tags {
                        guard let info = byID[tag.baseItem.id]?.first else { continue }
                        if tag.pickedUsages.count >= 2 {
                            newTagsInfo.mixedTags.append(info)
                        } else if tag.pickedUsages.contains(.category) {
                            newTagsInfo.categoryOnlyTags.append(info)
                        } else if tag.pickedUsages.contains(.depict) {
                            newTagsInfo.depictOnlyTags.append(info)
                        }
                    }

                    tagsInfo = newTagsInfo

                }
            } catch is CancellationError {
            } catch URLError.cancelled {
            } catch {
                logger.error("Failed to resolve file tags \(error)")
                tagsInfo = .init()
            }
        }
    }

    @ViewBuilder
    private var loadingView: some View {
        let itemCount = commonsCategories.count + depictIDs.count
        Color.clear.frame(height: Double(itemCount * 20))
            .overlay(alignment: .top) {
                ProgressView().progressViewStyle(.circular)
            }
    }

    @ViewBuilder
    private func mainView(tagsInfo: TagsInfo) -> some View {
        let mixedTags = tagsInfo.mixedTags
        let depictOnlyTags = tagsInfo.depictOnlyTags
        let categoryOnlyTags = tagsInfo.categoryOnlyTags

        if !mixedTags.isEmpty {
            VStack {
                Label {
                    Text("Depicted & categorized")

                } icon: {
                    HStack(spacing: 0) {
                        categoryIcon
                        depictIcon
                    }
                }
                .labelStyle(TagsContainerGroupHeadingStyle())

                tagList(mixedTags)
            }
        }
        if !depictOnlyTags.isEmpty {
            VStack {
                Label {
                    Text("Depicted objects")
                } icon: {
                    Image(systemName: "eye.circle.fill")
                        .foregroundStyle(.white, .depictTagPicker)
                }
                .labelStyle(TagsContainerGroupHeadingStyle())

                tagList(depictOnlyTags)
            }
        }

        if !categoryOnlyTags.isEmpty {
            VStack {
                Label {
                    Text(.categories)
                } icon: {
                    Image(systemName: "tag.circle.fill")
                        .foregroundStyle(.white, .categoryTagPicker)
                }
                .labelStyle(TagsContainerGroupHeadingStyle())

                tagList(categoryOnlyTags)
            }
        }
    }

    @ViewBuilder
    private var depictIcon: some View {
        Image(systemName: "eye.circle.fill")
            .foregroundStyle(.white, .depictTagPicker)
    }

    @ViewBuilder
    private var categoryIcon: some View {
        Image(systemName: "tag.circle.fill")
            .foregroundStyle(.white, .categoryTagPicker)
    }

    @ViewBuilder
    private func tagList(_ categoryInfos: [CategoryInfo]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(categoryInfos) { categoryInfo in
                FileDetailCategoryListItem(categoryInfo: categoryInfo)

                if categoryInfo != categoryInfos.last {
                    Divider()
                }
            }
        }
        .background(.regularMaterial, in: .rect(cornerRadius: 16))
    }
}

private struct TagsContainerGroupHeadingStyle: LabelStyle {
    func makeBody(configuration: Self.Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon

            configuration.title
                .font(.footnote)
                .foregroundStyle(.secondary)
                .bold()

            Spacer()
        }
        .padding(.leading)
    }
}


#Preview(traits: .previewEnvironment) {
    TagsContainerView(commonsCategories: ["Universe", "Ice", "Streets in Antarctica"], depictIDs: ["Q1", "Q42"])
}
