//
//  DraftTagsSection.swift
//  CommonsFinder
//
//  Created by Tom on 16.12.26.
//


import SwiftUI
import TipKit

struct DraftTagsSection: View {
    @Binding var tags: [TagItem]
    @Binding var isShowingTagsPicker: Bool
    let analysisInput: FileAnalysis.Input?

    var body: some View {
        Section {
            List {
                ForEach($tags) { tag in
                    TagPickerListRefineItem(tag: tag.wrappedValue) { tagType in
                        tags.toggleTagUsage(tagType, of: tag.id)
                    }
                }
                .onDelete { tags.remove(atOffsets: $0) }

                if !isShowingTagsPicker, !tags.isEmpty {
                    TipView(CategoryOrDepictedTip(), arrowEdge: .top)
                }
            }

            Button {
                isShowingTagsPicker = true
            } label: {
                Label("Add", systemImage: "plus")
            }
        } header: {
            Label("Category & Subject", systemImage: "tag")
        } footer: {
            Text("Add **categories** and define what the image **depicts**. This makes your image discoverable and useful.")
        }
    }
}
