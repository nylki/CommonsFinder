//
//  [TagItem]+mutatingFunctions.swift
//  CommonsFinder
//
//  Created by Tom on 15.12.26.
//

import Foundation

extension [TagItem] {
    mutating func removeTag(id: TagItem.ID) {
        guard let idx = firstIndex(where: { $0.id == id }) else {
            return
        }
        remove(at: idx)
    }

    mutating func toggleTagUsage(_ usageType: TagType, of id: TagItem.ID) {
        guard let idx = firstIndex(where: { $0.id == id }) else {
            return
        }
        if self[idx].pickedUsages.contains(usageType) {
            self[idx].pickedUsages.remove(usageType)
        } else {
            self[idx].pickedUsages.insert(usageType)
        }
    }

    // If tag is not yet inserted, insert it with a usage at the beginning of the list
    mutating func insertTagWithUsageAtStart(_ tag: TagItem) {
        let canUseAsCategory = tag.possibleUsages.contains(.category)
        let canUseAsDepict = tag.possibleUsages.contains(.depict)

        var tag = tag
        if canUseAsCategory {
            tag.pickedUsages.insert(.category)
        } else if canUseAsDepict {
            tag.pickedUsages.insert(.depict)
        } else {
            assertionFailure()
        }

        if let idx = firstIndex(where: { $0.id == tag.id }) {
            self[idx] = tag
        } else {
            self.insert(tag, at: 0)
        }
    }

}
