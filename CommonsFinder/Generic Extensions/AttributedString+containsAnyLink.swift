//
//  AttributedString+containsAnyLink.swift
//  CommonsFinder
//
//  Created by Tom on 30.11.26.
//

import Foundation
import SwiftUI

nonisolated extension AttributedString {
    var containsAnyLinks: Bool {
        runs[\.link]
            .contains { run in
                run.0 != nil
            }
    }

    var links: [URL] {
        runs[\.link]
            .compactMap { run in
                run.0
            }
    }
}
