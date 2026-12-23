//
//  Author+authorsString.swift
//  CommonsFinder
//
//  Created by Tom on 03.12.26.
//

import Foundation

nonisolated extension [MediaFile.Author] {
    var joinedAuthorsString: String? {
        guard !self.isEmpty else { return nil }

        let allAuthorsHaveEnoughInfo = self.allSatisfy({ author in
            (author.text ?? author.username) != nil
        })
        guard allAuthorsHaveEnoughInfo else {
            return nil
        }

        return
            self.map { author in
                if let username = author.username, let authorText = author.text, username != authorText {
                    return "\(authorText) (\(username))"
                } else if let someAuthorName = author.text ?? author.username {
                    return "\(someAuthorName)"
                } else if let someAuthorUrl = author.url?.absoluteString {
                    return "\(someAuthorUrl)"
                } else {
                    assertionFailure("we expect to have atleast username, author name/text or url (only wikidata id is insufficient here.")
                    return "Unknown Author"
                }
            }
            .joined(separator: ", ")
    }
}
