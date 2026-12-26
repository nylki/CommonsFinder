//
//  DraftTeaser.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 21.01.25.
//

import CommonsAPI
import GRDBQuery
import NukeUI
import SwiftUI
import os.log

struct DraftTeaser: View {
    let draft: MediaFileDraft

    @Environment(Navigation.self) private var navigation
    @Environment(AccountModel.self) private var account
    @Environment(UploadManager.self) private var uploadManager
    @Environment(\.appDatabase) private var appDatabase
    @Namespace private var navigationNamespace
    @Environment(\.locale) private var locale

    @State private var isShowingDeleteDialog = false
    @State private var isShowingUploadDialog = false
    @State private var isShowingErrorSheet = false

    private func editDraft() {
        navigation.editDraft(draft: draft)
    }

    private func showDeleteDialog() {
        isShowingDeleteDialog = true
    }

    private func showUploadDialog() {
        isShowingUploadDialog = true
    }

    private func continueUpload() {
        isShowingErrorSheet = false
        if let activeUser = account.activeUser {
            do {
                try appDatabase.updateDraft(id: draft.id, withPublishingError: nil)
            } catch {
                logger.error("Failed to reset draft publishing errors when continueing upload.")
            }

            uploadManager.upload(draft, username: activeUser.username)
        }
    }


    var body: some View {
        lazy var publishingState = draft.publishingState

        let canUpload = draft.uploadPossibleStatus == .uploadPossible && account.activeUser != nil && draft.publishingState == nil
        let isPublishingCurrently = publishingState != nil && draft.publishingError == nil


        VStack {
            Button(action: editDraft) {
                imageView
                    .overlay(alignment: .bottomTrailing) {
                        ZStack {
                            if canUpload {
                                Button(.publish, systemImage: "arrowshape.up.fill", action: showUploadDialog)
                            } else if publishingState == nil {
                                Button(.edit, systemImage: "square.and.pencil", action: editDraft)
                            }
                        }
                        .buttonStyle(.glass)
                        .padding()
                    }
                    .blur(radius: isPublishingCurrently ? 20 : 0)
            }
            .frame(height: 200)
            .buttonStyle(MediaCardButtonStyle())
            .overlay {
                uploadProgressOverlay
            }

            DraftTeaserInfoView(name: draft.name, statusLine: nil, combinedFileSizeInByte: draft.size, count: 1)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 5)
        }
        .frame(width: 200)
        .contentShape(.contextMenuPreview, .rect(cornerRadius: 18))
        .contextMenu(
            menuItems: {
                if !isPublishingCurrently {
                    if canUpload {
                        Button(.publish, systemImage: "arrowshape.up", action: showUploadDialog)
                    }
                    if draft.publishingState != .creatingWikidataClaims {
                        Button(.edit, systemImage: "pencil", action: editDraft)
                    }

                    Divider()

                    Button(.delete, systemImage: "trash", role: .destructive, action: showDeleteDialog)
                } else {
                    // TODO: show more upload info?
                }
            },
            preview: {
                imageView
            }
        )
        .disabled(isPublishingCurrently)
        .geometryGroup()
        .confirmationDialog("Are you sure you want to delete the Draft?", isPresented: $isShowingDeleteDialog, titleVisibility: .visible) {
            Button(.delete, systemImage: "trash", role: .destructive) {
                do {
                    try appDatabase.delete(draft)
                } catch {
                    logger.error("Failed to delete drafts \(error)")
                }
            }

            Button(.cancel, role: .cancel) {
                isShowingDeleteDialog = false
            }
        }
        .confirmationDialog("Start upload to Wikimedia Commons now?", isPresented: $isShowingUploadDialog, titleVisibility: .visible) {
            Button(.upload, systemImage: "square.and.arrow.up") {
                if let activeUser = account.activeUser {
                    uploadManager.upload(draft, username: activeUser.username)
                }
            }

            Button(.cancel, role: .cancel) {
                isShowingDeleteDialog = false
            }
        }
    }

    @ViewBuilder
    private var imageView: some View {
        BaseDraftImageView(draft: draft, size: .resized)
            .clipShape(.rect(cornerRadius: 16))
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
    }

    @ViewBuilder
    private var uploadProgressOverlay: some View {

        lazy var publishingState = draft.publishingState
        lazy var publishingError = draft.publishingError

        ZStack {
            if publishingError != nil {
                errorButton
            } else if let publishingState {
                switch publishingState {
                case .uploading(let progress):
                    if progress >= 1 {
                        ProgressView().progressViewStyle(.circular)
                    } else {
                        Text("\(Int(progress * 100))%")
                            .padding(5)
                            .contentTransition(.numericText(countsDown: false))
                            .font(.system(size: 38))
                            .bold()
                            .foregroundStyle(.regularMaterial)
                            .shadow(radius: 10)
                    }
                case .creatingWikidataClaims:
                    ProgressView().progressViewStyle(.circular)
                case .published:
                    Image(systemName: "checkmark.circle.fill")
                        .aspectRatio(contentMode: .fit)
                        .font(.system(size: 120))
                        .padding()
                        .foregroundStyle(.regularMaterial)
                        .transition(.blurReplace.animation(.bouncy(extraBounce: 0.2)))
                }
            }
        }
        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
        .padding()
        .clipShape(.rect(cornerRadius: 16))
        .animation(.default, value: publishingState)
        .animation(.default, value: publishingError)
        .onChange(of: draft.publishingState) {
            if draft.publishingState == .published {
                isShowingErrorSheet = false
            }
        }
        .publishingErrorDetailsSheet(
            draft.publishingState,
            draft.publishingError,
            isPresented: $isShowingErrorSheet,
            onEditDraft: editDraft,
            onDeleteDraft: showDeleteDialog,
            onContinueUpload: continueUpload
        )
    }


    private var errorButton: some View {
        Button {
            isShowingErrorSheet = true
        } label: {
            Label(.uploadFailed, systemImage: "exclamationmark.triangle.fill")
                .symbolRenderingMode(.hierarchical)

        }
        .transition(.blurReplace.animation(.bouncy))
        .foregroundStyle(.primary)
        .buttonStyle(.glass)
    }
}


#Preview(traits: .previewEnvironment) {
    ScrollView(.horizontal) {
        HStack {
            DraftTeaser(draft: .makeRandomDraft(id: "1"))
            DraftTeaser(draft: .makeRandomDraft(id: "2"))
            DraftTeaser(draft: .makeRandomDraft(id: "3"))
        }
        .scenePadding()
    }
}
