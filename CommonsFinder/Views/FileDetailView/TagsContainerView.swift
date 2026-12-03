//
//  TagsContainerView.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 29.03.25.
//

import Foundation
import SwiftUI

struct TagsContainerView: View {

    let tags: [TagItem]

    var body: some View {
        GroupBox("Category & Subject") {
            VStack(alignment: .leading) {
                ForEach(tags) { tag in
                    NavigationLink(value: NavigationStackItem.wikidataItem(.init(tag.baseItem))) {
                        TagLabel(tag: tag)
                    }
                    .foregroundStyle(.primary)
                    .buttonStyle(.plain)
                }
            }
        }
        .groupBoxStyle(FileGroupBoxStyle())
    }
}

#Preview {
    TagsContainerView(tags: [.init(.earth, pickedUsages: [.depict])])
}
