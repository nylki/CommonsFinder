//
//  URL+absoluteStringWithoutQueryParams.swift
//  CommonsFinder
//
//  Created by Tom on 27.11.26.
//

import Foundation
import RegexBuilder

nonisolated extension URL {
    var absoluteStringWithoutQueryParams: String {
        guard var components = URLComponents(url: self, resolvingAgainstBaseURL: true) else {
            return absoluteString
        }
        components.query = nil
        components.fragment = nil
        return components.string ?? absoluteString
    }

    /// without protocol, trailing slash and without "www."
    var simplifiedDisplayString: String {
        (absoluteString.removingPercentEncoding ?? absoluteString).simplifiedDisplayString
    }
}

nonisolated extension String {
    /// without protocol, trailing slash and without "www."
    var simplifiedDisplayString: String {
        replacing(
            Regex {
                "http"
                Optionally("s")
                "://"
                Optionally("www.")
                Capture {
                    OneOrMore(.whitespace.inverted, .reluctant)
                }
                ZeroOrMore("/")
                Lookahead {
                    ChoiceOf {
                        One(.whitespace)
                        Anchor.endOfSubject
                    }
                }
            }
        ) {
            String($0.1)
        }
    }
}
