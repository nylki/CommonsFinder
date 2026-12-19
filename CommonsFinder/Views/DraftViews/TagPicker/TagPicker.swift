// Kept for reference, may be useful for future use.

////
////  TagPicker.swift
////  CommonsFinder
////
////  Created by Tom on 15.12.26.
////
//
//import CommonsAPI
//import CoreLocation
//import GeoToolbox
//import MapKit
//import OrderedCollections
//import SwiftUI
//import TipKit
//import os.log
//

//
//struct TagPicker: View {
//    @Binding var tags: [TagItem]
//
//    let analysisInput: FileAnalysis.Input?
//
//    @Environment(FileAnalysis.self) private var fileAnalysis
//    @Environment(\.appDatabase) private var appDatabase
//    @Environment(\.dismiss) private var dismiss
//    @Namespace private var namespace
//
//    @State private var isPresentingSheet = false
//
//    private var pickedCategories: [TagItem] {
//        tags.filter { $0.pickedUsages.contains(.category) }
//    }
//    private var pickedDepictions: [TagItem] {
//        tags.filter { $0.pickedUsages.contains(.depict) }
//    }
//
//
//    var body: some View {
//        NavigationStack {
//
//            List($tags, editActions: .delete) { tag in
//
//                TagPickerListRefineItem(tag: tag.wrappedValue) { tagType in
//                    tags.toggleTagUsage(tagType, of: tag.id)
//                }
//                .popoverTip(isPresentingSheet ? nil : CategoryOrDepictedTip(), arrowEdge: .top)
//            }
//            .animation(.default, value: tags)
//            .scrollDismissesKeyboard(.immediately)
//            .navigationTitle("Category & Subject")
//            //            .modifier(SoftFallbackScrollEdgeEffectStyle(edge: .top))
//            .toolbarTitleDisplayMode(.inline)
//            .toolbar { toolbar }
//            .fallbackSafeAreaBar(edge: .top) {
//                NavHeader(
//                    namespace: namespace,
//                    categoryCount: pickedCategories.count,
//                    depictCount: pickedDepictions.count,
//                    onShowPickedResults: {
//                        isPresentingSheet = false
//                    }
//                )
//                .frame(minWidth: 0, maxWidth: .infinity)
//            }
//        }
//        .onDisappear {
//            withAnimation {
//                tags = tags.filter { $0.pickedUsages.isEmpty == false }
//            }
//        }
//        .sheet(isPresented: $isPresentingSheet) {
//            TagPickerSuggestionAndSearchSheet(tags: $tags, analysisInput: analysisInput)
//        }
//        .animation(.default, value: isPresentingSheet)
//        .task {
//            if tags.isEmpty {
//                isPresentingSheet = true
//            }
//        }
//        .task(id: analysisInput) {
//            guard let analysisInput else { return }
//            fileAnalysis.startAnalyzingIfNeeded(analysisInput)
//        }
//    }
//
//    @ToolbarContentBuilder
//    private var toolbar: some ToolbarContent {
//        if !isPresentingSheet {
//            ToolbarItem(placement: .bottomBar) {
//                Button("Nearby Locations", systemImage: "sparkle.magnifyingglass") {
//                    isPresentingSheet = true
//                }
//            }
//        }
//    }
//}
//
//
//private struct NavHeader: View {
//    let namespace: Namespace.ID
//    let categoryCount: Int
//    let depictCount: Int
//    let onShowPickedResults: () -> Void
//
//    @Environment(\.dismiss) private var dismiss
//
//    var body: some View {
//        if #available(iOS 26.0, *) {
//            header
//                .padding([.horizontal, .top])
//                .padding(.bottom, 10)
//        } else {
//            header
//                .padding([.horizontal, .top])
//                .padding(.bottom, 10)
//                .background(Color(uiColor: .systemBackground))
//                .safeAreaInset(edge: .bottom) {
//                    Divider()
//                }
//        }
//
//    }
//
//    private var header: some View {
//        HStack {
//            Button {
//                onShowPickedResults()
//            } label: {
//                HStack {
//                    Text("\(categoryCount) categories")
//                        .underline(color: .categoryTagPicker)
//                        .bold()
//                        .contentTransition(.numericText(value: Double(categoryCount)))
//
//                    if categoryCount >= 1 {
//                        Image(systemName: "checkmark.circle.fill")
//                            .foregroundStyle(.categoryTagPicker)
//                            .transition(.scale)
//                    }
//                }
//            }
//            .animation(.bouncy(duration: 0.6, extraBounce: 0.15), value: categoryCount)
//            .accentColor(.primary)
//
//
//            Spacer(minLength: 0)
//
//            Button {
//                onShowPickedResults()
//            } label: {
//                HStack {
//                    Text("\(depictCount) depicted concepts")
//                        .underline(color: .depictTagPicker)
//                        .bold()
//                        .contentTransition(.numericText(value: Double(depictCount)))
//
//                    if depictCount >= 1 {
//                        Image(systemName: "checkmark.circle.fill")
//                            .foregroundStyle(.depictTagPicker)
//                            .transition(.scale)
//                    }
//                }
//            }
//            .accentColor(.primary)
//            .animation(.bouncy(duration: 0.6, extraBounce: 0.15), value: depictCount)
//        }
//
//    }
//}
//
//
//#Preview(traits: .previewEnvironment) {
//    @Previewable @State var tags: [TagItem] = [.init(.earth, pickedUsages: [.category])]
//
//    NavigationStack {
//        TagPicker(
//            tags: $tags,
//            analysisInput: .fileLocation(.init(latitude: 51.477811, longitude: -0.001475), horizontalError: 10, bearing: 90)
//        )
//    }
//}
