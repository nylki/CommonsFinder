//
//  FileDetailTagListItem.swift
//  CommonsFinder
//
//  Created by Tom on 03.12.26.
//

import Foundation
import SwiftUI

struct FileDetailCategoryListItem: View {
    let category: Category

    var body: some View {
        HStack {
            navLink
            Spacer(minLength: 0)
            menu
        }

        .fixedSize(horizontal: false, vertical: true)
        .geometryGroup()
        .modifier(CategoryContextMenu(item: .init(category)))
    }

    @ViewBuilder
    private var navLink: some View {
        NavigationLink(value: NavigationStackItem.wikidataItem(.init(category))) {
            TagListItemText(category: category)
                .padding(.leading)
                .padding(.vertical)
        }
        .foregroundStyle(.primary)
    }

    private var menu: some View {
        Menu {
            CategoryContextMenuList(item: .init(category))
        } label: {
            Image(systemName: "ellipsis")
                .frame(minHeight: 0, maxHeight: .infinity)
                .padding(.horizontal)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    FileDetailCategoryListItem(category: .randomItem(id: "1"))
}
