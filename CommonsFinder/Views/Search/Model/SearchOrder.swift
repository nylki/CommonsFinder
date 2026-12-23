//
//  SearchOrder.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 02.05.25.
//

import Foundation

nonisolated enum SearchOrder: String, Hashable, Equatable, CaseIterable, CustomLocalizedStringResourceConvertible, Sendable {
    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .relevance: .relevant
        case .newest: .newest
        case .oldest: .oldest
        case .nameAscending: .ascending
        case .nameDescending: .descending
        }
    }

    static let defaultCase = Self.relevance

    case relevance
    case newest
    case oldest
    case nameAscending
    case nameDescending
}
