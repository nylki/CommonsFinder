//
//  TagPickerListButton.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 20.04.25.
//

import NukeUI
import SwiftUI

struct TagPickerListAddRemoveItem: View {
    let category: Category
    let isPicked: Bool

    let onAdd: () -> Void
    let onRemove: () -> Void

    @State private var tapCount = 0

    private func onTap() {
        tapCount += 1
        if isPicked {
            onRemove()
        } else {
            onAdd()
        }
    }

    var body: some View {
        HStack(alignment: .top) {
            TagPickerSquareImage(category: category)
                .padding(.horizontal, 5)
            VStack {
                HStack {
                    TagListItemText(category: category)
                    Spacer(minLength: 0)

                    Button(action: onTap) {
                        Image(systemName: isPicked ? "checkmark" : "plus")
                            .contentTransition(.symbolEffect(.replace))
                            .foregroundStyle(isPicked ? .green : .primary)
                            .bold()
                            .padding(10)
                            .background(Color(.secondarySystemFill), in: .circle)
                            .padding(.horizontal)

                    }

                }
            }
        }
        .sensoryFeedback(.selection, trigger: tapCount)
        .geometryGroup()
    }

}


struct TagPickerListRefineItem: View {
    let tag: TagItem
    let onToggle: (_ tagType: TagType) -> Void

    @State private var usageChangingTapCount = 0

    var body: some View {

        let hasPickedUsages = !tag.pickedUsages.isEmpty

        HStack(alignment: .top) {
            TagPickerSquareImage(category: tag.baseItem)
                .padding(.horizontal, 5)
            VStack {
                HStack {
                    TagListItemText(category: tag.baseItem)
                    Spacer(minLength: 0)

                }
                if usageChangingTapCount != 0 || hasPickedUsages {
                    pickerButtons
                }


            }
        }
        .sensoryFeedback(.selection, trigger: usageChangingTapCount)
        .geometryGroup()
    }


    @ViewBuilder private var pickerButtons: some View {
        let canUseAsCategory = tag.possibleUsages.contains(.category)
        let canUseAsDepict = tag.possibleUsages.contains(.depict)
        HStack {
            if canUseAsCategory {
                Button("Category", systemImage: "tag") {
                    usageChangingTapCount += 1
                    withAnimation(.bouncy) {
                        onToggle(TagType.category)
                    }

                }
                .buttonStyle(TagToggleButtonStyle(isActive: tag.pickedUsages.contains(.category), type: .category))
            }
            if canUseAsDepict {
                Button("Depicts", systemImage: "eye") {
                    usageChangingTapCount += 1
                    withAnimation(.bouncy) {
                        onToggle(TagType.depict)
                    }

                }
                .buttonStyle(TagToggleButtonStyle(isActive: tag.pickedUsages.contains(.depict), type: .depict))
            }

            Spacer(minLength: 0)
        }
    }
}


private struct TagPickerSquareImage: View {
    let category: Category
    var body: some View {
        if let imageRequest = category.thumbnailImage {
            LazyImage(request: imageRequest, transaction: .init(animation: .linear)) { imageState in
                if let image = imageState.image {
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                } else {
                    Image(systemName: "photo")
                        .resizable()
                        .scaledToFit()
                        .padding(5)
                        .frame(width: 44, height: 44)
                        .background(.thinMaterial, in: .rect(cornerRadius: 8))
                }
            }
            .clipShape(.rect(cornerRadius: 8))
        } else {
            Image(systemName: "photo")
                .resizable()
                .scaledToFit()
                .padding(5)
                .frame(width: 44, height: 44)
                .background(.thinMaterial, in: .rect(cornerRadius: 8))
        }
    }
}


struct TagToggleButtonStyle: ButtonStyle {
    let isActive: Bool
    let type: TagType

    var baseColor: Color {
        switch type {
        case .category:
            Color(.categoryTagPicker)
        case .depict:
            Color(.depictTagPicker)
        }
    }

    private func foregroundColor(isPressed: Bool) -> Color {
        let activeColor = baseColor.mix(with: .primary, by: 0.4)

        return if isActive {
            if isPressed {
                Color.secondary
            } else {
                activeColor
            }

        } else {
            if isPressed {
                activeColor
            } else {
                Color.secondary
            }
        }
    }


    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.footnote.weight(.semibold))
            .bold()
            .foregroundStyle(foregroundColor(isPressed: configuration.isPressed))
            .padding(.vertical, 8)
            .padding(.horizontal, 13)
            .background(isActive ? baseColor.opacity(0.2) : Color.clear, in: Capsule())
            .overlay {
                Capsule()
                    .stroke(lineWidth: 1)
                    .foregroundStyle(
                        isActive ? .clear : Color(.systemGray3)
                    )
            }
            .scaleEffect(configuration.isPressed ? 1.1 : 1)
            .animation(.default, value: configuration.isPressed)
    }
}


#Preview {
    VStack {
        Button("Press Me", systemImage: "star") {}
            .buttonStyle(TagToggleButtonStyle(isActive: true, type: .category))

        Button("Press Me", systemImage: "star") {}
            .buttonStyle(TagToggleButtonStyle(isActive: false, type: .category))

        Button("Press Me", systemImage: "star") {}
            .buttonStyle(TagToggleButtonStyle(isActive: true, type: .depict))

        Button("Press Me", systemImage: "star") {}
            .buttonStyle(TagToggleButtonStyle(isActive: false, type: .depict))
    }
}
