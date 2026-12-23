//
//  FallbackScrollEdgeEffect.swift
//  CommonsFinder
//
//  Created by Tom on 08.12.26.
//

import SwiftUI

struct SoftFallbackScrollEdgeEffectStyle: ViewModifier {

    let edge: Edge.Set
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.scrollEdgeEffectStyle(.soft, for: edge)
        } else {
            content
        }
    }
}
