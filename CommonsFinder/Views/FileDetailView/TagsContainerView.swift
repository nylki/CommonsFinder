//
//  TagsContainerView.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 29.03.25.
//

import Foundation
import SwiftUI

struct TagsContainerView: View {

    init(tags: [TagItem]) {
        var mixedTags: [TagItem] = .init()
        var categoryOnlyTags: [TagItem] = .init()
        var depictOnlyTags: [TagItem] = .init()

        for tag in tags {
            if tag.pickedUsages.count >= 2 {
                mixedTags.append(tag)
            } else if tag.pickedUsages.contains(.category) {
                categoryOnlyTags.append(tag)
            } else if tag.pickedUsages.contains(.depict) {
                depictOnlyTags.append(tag)
            }
        }

        self.mixedTags = mixedTags
        self.categoryOnlyTags = categoryOnlyTags
        self.depictOnlyTags = depictOnlyTags
    }

    private let mixedTags: [TagItem]
    private let depictOnlyTags: [TagItem]
    private let categoryOnlyTags: [TagItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {

            Text("Category & Subject")
                .font(.title3)

            if !mixedTags.isEmpty {
                VStack {
                    Label {
                        Text("Category & Subject")

                    } icon: {
                        HStack(spacing: 0) {
                            categoryIcon
                            depictIcon
                        }
                    }
                    .labelStyle(TagsContainerGroupHeadingStyle())

                    tagList(tags: mixedTags)
                }
            }
            if !depictOnlyTags.isEmpty {
                VStack {
                    Label {
                        Text("Subjects")
                    } icon: {
                        Image(systemName: "eye.circle.fill")
                            .foregroundStyle(.white, .depictTagPicker)
                    }
                    .labelStyle(TagsContainerGroupHeadingStyle())

                    tagList(tags: depictOnlyTags)
                }
            }

            if !categoryOnlyTags.isEmpty {
                VStack {
                    Label {
                        Text("Categories")
                    } icon: {
                        Image(systemName: "tag.circle.fill")
                            .foregroundStyle(.white, .categoryTagPicker)
                    }
                    .labelStyle(TagsContainerGroupHeadingStyle())

                    tagList(tags: categoryOnlyTags)
                }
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
    private func tagList(tags: [TagItem]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(tags) { tag in
                FileDetailCategoryListItem(category: tag.baseItem)

                if tag != tags.last {
                    Divider()
                }
            }
        }
        .background(.regularMaterial, in: .rect(cornerRadius: 16))
    }
}

private struct TagsContainerGroupHeadingStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon

            configuration.title
                .font(.caption)
                .bold()

            Spacer()
        }
        .padding(.leading)
    }
}


#Preview(traits: .previewEnvironment) {
    TagsContainerView(tags: [
        .init(.earth, pickedUsages: [.depict]),
        .init(.earthNoImage, pickedUsages: [.depict, .category]),
        .init(.earth, pickedUsages: [.depict]),
        .init(.testItemNoDesc, pickedUsages: [.category]),
        .init(.testItemNoLabel, pickedUsages: [.category]),
    ])
}
