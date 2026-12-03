//
//  MediaFile+attributedString.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 05.11.24.
//

import Foundation
import RegexBuilder
import SwiftSoup
import SwiftUI
import os.log

extension AttributedString {
    @concurrent
    nonisolated static func parse(htmlOrString: String, font: Font = .body) async -> AttributedString? {
        do {
            let allowList =
                try Whitelist
                .simpleText()
                .addTags("a", "div", "span", "href", "p", "table", "tbody", "tr", "td", "br")
                .addAttributes("a", "href")
                .addAttributes("div", "style")
                .addCSSProperties("div", "display")
                .addProtocols("a", "href", "http", "https")

            guard let clean = try SwiftSoup.clean(htmlOrString, "https://commons.wikimedia.org", allowList) else {
                return nil
            }

            let document = try SwiftSoup.parseBodyFragment(clean)
            guard let body = document.body() else { return nil }

            var attributedString = AttributedString()

            for parsed in body.getChildNodes().compactMap(parseElementRecursive) {
                attributedString.append(parsed)
            }

            attributedString.foregroundColor = .primary
            return attributedString
        } catch {
            return nil
        }
    }

    nonisolated static func parseElementRecursive(node: Node) -> AttributedString? {
        if let textNode = node as? TextNode {
            return AttributedString(textNode.text())
        }
        guard let el = node as? Element else {
            return nil
        }
        if el.tagName() == "br" {
            return .init("\n")
        }
        let style = (try? el.attr("style")) ?? ""
        // if "display:none": discards element and its children
        if style.contains("display:none") {
            return nil
        }


        var part = AttributedString()

        for parsed in el.getChildNodes().compactMap(parseElementRecursive) {
            part.append(parsed)
        }
        if el.tagName() == "a", let urlString = try? el.attr("href"),
            let url = URL(string: urlString)
        {
            part.link = url
            part.underlineStyle = .single
        }

        return part
    }
}
