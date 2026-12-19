//
//  CategoryOrDepictedTip.swift
//  CommonsFinder
//
//  Created by Tom on 15.12.26.
//

import TipKit

struct CategoryOrDepictedTip: Tip {
    let id: String = "CategoryOrDepictedTip"

    var options: [any TipOption] {
        MaxDisplayCount(2)
    }

    var title: Text {
        Text("Category or Depicted?")
    }


    var message: Text? {
        let category = Text("Category", comment: "Used in a Tip explaining what categories and depicted means.")
            .bold()
            .foregroundStyle(Color("categoryTagPickerColor"))

        let depicted = Text("Depicted", comment: "Used in a Tip explaining what categories and depicted means.")
            .bold()
            .foregroundStyle(Color("depictTagPickerColor"))

        return Text(
            "\(category) files the photo on Commons, so people browsing that topic find it. \(depicted) says what is visible in the image. Often both are useful to add."
        )
    }
}
