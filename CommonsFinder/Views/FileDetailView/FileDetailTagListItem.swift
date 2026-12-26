//
//  FileDetailTagListItem.swift
//  CommonsFinder
//
//  Created by Tom on 03.12.26.
//

import Foundation
import SwiftUI

struct FileDetailCategoryListItem: View {
    let categoryInfo: CategoryInfo

    var body: some View {
        HStack(spacing: 0) {
            navLink
            menu
        }
        .fixedSize(horizontal: false, vertical: true)
        .geometryGroup()
        .modifier(CategoryContextMenu(item: categoryInfo))
    }

    @ViewBuilder
    private var navLink: some View {
        NavigationLink(value: NavigationStackItem.wikidataItem(categoryInfo)) {
            HStack(spacing: 0) {
                TagListItemText(category: categoryInfo.base)
                    .padding()
                Spacer(minLength: 0)
            }
        }
        .foregroundStyle(.primary)
    }

    private var menu: some View {
        Menu {
            CategoryContextMenuList(item: categoryInfo)
        } label: {
            Image(systemName: "ellipsis")
                .frame(minHeight: 0, maxHeight: .infinity)
                .padding(.horizontal)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview(traits: .previewEnvironment) {
    FileDetailCategoryListItem(categoryInfo: .randomItem(id: "1"))
}
