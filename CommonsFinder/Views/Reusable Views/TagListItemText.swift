//
//  TagListItemText.swift
//  CommonsFinder
//
//  Created by Tom on 08.12.26.
//

import SwiftUI

struct TagListItemText: View {

    let category: Category

    private var baseItem: Category {
        category
    }

    private var label: String {
        baseItem.label ?? baseItem.commonsCategory ?? baseItem.wikidataId ?? ""
    }

    private var description: String? {
        baseItem.description
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text(label)
                .fontWeight(.semibold)
                .lineLimit(2)
            if let description {
                Text(description)
                    .font(.subheadline)
                    .lineLimit(2)
            }
            if let commonsCategory = baseItem.commonsCategory, commonsCategory != label {
                Text(commonsCategory)
                    .font(.footnote)
                    .lineLimit(1)
                    .foregroundStyle(.secondary)
            }
        }
        .multilineTextAlignment(.leading)
        .allowsTightening(true)

    }
}

#Preview {
    TagListItemText(category: .randomItem(id: "1"))
}
