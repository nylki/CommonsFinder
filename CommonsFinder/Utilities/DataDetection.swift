//
//  DataDetection.swift
//  CommonsFinder
//
//  Created by Tom on 16.11.26.
//

import Algorithms
import DataDetection
import Foundation
import RegexBuilder
import SwiftSoup
import os.log

nonisolated
    struct SourceDetails: Codable, Hashable, Equatable
{
    let cleanPlaintext: String
    let links: [SourceLink]

    struct SourceLink: Codable, Hashable, Equatable {
        let text: String?
        let url: URL
        let className: String?
    }
}

enum DataDetection {
    @concurrent
    static func extractSourceDetails(fromRawSourceText text: String) async throws -> SourceDetails? {
        var links: [SourceDetails.SourceLink] = []

        guard let clean = try SwiftSoup.clean(text, "https://commons.wikimedia.org", .relaxed().removeTags("img", "script")) else {
            return nil
        }

        let document = try SwiftSoup.parseBodyFragment(clean)
        guard let body = document.body() else { return nil }

        let cleanPlaintext = try body.text().simplifiedDisplayString

        links = try document.select("a[href]")
            .compactMap { a in
                if let urlString = try? a.absUrl("href"), let url = URL(string: urlString) {
                    .init(text: try? a.text(), url: url, className: try? a.className())
                } else {
                    nil
                }
            }

        let uniqueLinks = links.uniqued(on: \.url)

        return .init(cleanPlaintext: cleanPlaintext, links: uniqueLinks)
    }

    //    @concurrent static func urls(inText text: String) async -> [URL] {
    //        var result: [URL] = []
    //
    //        if #available(iOS 26.0, *) {
    //            for await match in text.dataDetectorMatches([.link]) {
    //                if case .link(let link) = match.details {
    //                    result.append(link.url)
    //                }
    //            }
    //        } else {
    //            logger.warning("url detection not supported returning empty list")
    //        }
    //
    //        return result
    //    }
}
