//
//  BookmarksUnavailableView.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 23.06.25.
//

import SwiftUI

struct BookmarksUnavailableView: View {
    var body: some View {
        ContentUnavailableView(
            .noBookmarks,
            systemImage: "bookmark.slash"
        )
    }
}

#Preview {
    BookmarksUnavailableView()
}
