//
//  AttributionDetailView.swift
//  CommonsFinder
//
//  Created by Tom on 12.11.26.
//

import CommonsAPI
import SwiftUI
import os.log

struct AttributionDetailView: View {
    let mediaFile: MediaFile

    @Environment(Navigation.self) private var navigation
    @Environment(SearchModel.self) private var searchModel
    
    @State private var isShowingDetailsSheet = false
    @State private var isShowingAuthorUploaderPopover = false

    private var authorAttributedString: AttributedString? {
        if let authorRaw = mediaFile.authorRaw {
            AttributedStringCache.shared[authorRaw]
        } else {
            nil
        }
        
    }
    
    private var authorCleanString: String? {
        if let authorAttributedString {
            String(authorAttributedString.characters).trimmingCharacters(in: .whitespaces)
        } else {
            mediaFile.authorRaw ?? "Unknown"
        }
    }

    var isFileCreatedByUploader: Bool {

        if let sourceWikidataID = mediaFile.sourceWikidataID {
            // TODO: better use "tagged" typo for easier access to these values
            // originalCreationByUploader http://www.wikidata.org/entity/Q66458942
            if sourceWikidataID == "Q66458942" { return true }
        }

        if let sourceTextRaw = mediaFile.sourceTextRaw {
            if sourceTextRaw.contains("int-own-work") || sourceTextRaw.contains("own work") || sourceTextRaw.contains("self-photographed") {
                return true
            }
        }

        if let authorCleanString, authorCleanString == mediaFile.username {
            return true
        }

        return false
    }
    
    var authorLink: URL? {
        authorAttributedString?.links.first
    }

    private var parsedWikitextDate: Date? {
        guard let parsedWikitextDateString = mediaFile.parsedWikitextDateString else { return nil }

        if let dateParsedWithTime = try? Date(parsedWikitextDateString, strategy: .iso8601.year().month().day().time(includingFractionalSeconds: false).dateSeparator(.dash)) {
            return dateParsedWithTime
        } else if let dateParsed = try? Date(parsedWikitextDateString, strategy: .iso8601.year().month().day().dateSeparator(.dash)) {
            return dateParsed
        } else {
            return nil
        }
    }


    var body: some View {
        VStack {
            VStack(alignment: .leading) {
                Text("License & Attribution")
                    .font(.headline)

                VStack(alignment: .leading) {
                    let authorLabel = AuthorLineLabel(
                        name: authorCleanString,
                        isFileCreatedByUploader: isFileCreatedByUploader
                    )
                    Menu {
                        
                        
                        if isFileCreatedByUploader {
                            Button("View uploads by \(mediaFile.username)", systemImage: "photo.stack") {
                                isShowingAuthorUploaderPopover = false
                                navigation.openUserUploads(username: mediaFile.username)
                            }
                            
                            // TODO: send wiki love button for current file
                        }
                        
                        if let authorLink {
                            Link(destination: authorLink) {
                                Label {
                                    Text("Open author website")
                                    Text(authorLink.simplifiedDisplayString)
                                        .font(.caption)
                                } icon: {
                                    Image(systemName: "globe")
                                }
                            }
                        }
                        Divider()
     
                        if let authorCleanString {
                            Button("Search for \"\(authorCleanString)\"", systemImage: "magnifyingglass") {
                                navigation.searchInSearch(text: authorCleanString, searchModel: searchModel)
                            }
                        }
                        
                    } label: {
                        authorLabel
                    }

                    dateOriginalLine


                    Divider()
                        .padding(.vertical, 3)

                    if isFileCreatedByUploader {
                        uploadedDateLine
                    }
                    licenseLine
                    sourceLine

                }
                .accentColor(.primary)
                .padding()
                .background(.regularMaterial, in: .rect(cornerRadius: 16))
            }

            if !isFileCreatedByUploader {
                VStack(alignment: .leading) {
                    NavigationLink(value: NavigationStackItem.userUploads(username: mediaFile.username)) {
                        UploaderLineLabel(username: mediaFile.username)
                    }

                    uploadedDateLine

                }
                .accentColor(.primary)
                .padding()
                .background(.regularMaterial, in: .rect(cornerRadius: 16))
            }
        }


        .sheet(isPresented: $isShowingDetailsSheet) {
            AttributionSheet(mediaFile: mediaFile)
        }
    }

    private var sourceLine: some View {
        SourceLine(
            isFileCreatedByUploader: isFileCreatedByUploader,
            sourceTextRaw: mediaFile.sourceTextRaw,
            sourceWikidataID: mediaFile.sourceWikidataID
        )
    }

    @ViewBuilder
    private var licenseLine: some View {

        let licenseIcon = Image(systemName: "scroll")
        let licenseText = Text(mediaFile.licenseShortName ?? String(localized: "Unknown License"))
        let caption: Text? =
            if let licenseGroup = mediaFile.licenseGroup {
                switch licenseGroup {
                case .cc0:
                    Text("Credit optional")
                case .ccBy:
                    Text("Credit required")
                case .ccBySa:
                    Text("Credit required · Share alike")
                case .pd:
                    Text("Credit optional")
                default:
                    if licenseGroup.attributionRequired, licenseGroup.shareAlike {
                        Text("Credit required · Share alike")
                    } else if licenseGroup.attributionRequired {
                        Text("Credit required")
                    } else {
                        nil
                    }
                }
            } else if mediaFile.attributionRequiredWithFallback == nil {
                Text("Credit required")
            } else {
                nil
            }

        Button {
            isShowingDetailsSheet = true
        } label: {
            AttributionRow(
                leadingIcon: licenseIcon,
                trailingIcon: Image(systemName: "info.circle"),
                mainText: licenseText,
                caption: caption
            )
        }
    }

    @ViewBuilder
    private var dateOriginalLine: some View {
        let originalDate = mediaFile.dateTimeWikibase
        let parsedWikitextDateString = mediaFile.parsedWikitextDateString

        let preciseDate = originalDate?.preciseDate ?? parsedWikitextDate

        let dateText: Text =
            if let preciseDate {
                Text(verbatim: preciseDate.formatted(Date.FormatStyle(date: .long, time: .omitted, timeZone: .gmt)))
            } else if let localizedFormattedString = originalDate?.localizedFormattedString {
                Text(localizedFormattedString)
            } else if let parsedWikitextDateString {
                Text(parsedWikitextDateString)
            } else {
                Text("Unknown date")
            }


        AttributionRow(
            leadingIcon: Image(systemName: "calendar"),
            trailingIcon: nil,
            mainText: dateText,
            caption: Text("Creation date")
        )
        
    }

    @ViewBuilder
    private var uploadedDateLine: some View {
        let uploadDate = mediaFile.uploadDate

        AttributionRow(
            leadingIcon: Image(systemName: "arrow.up"),
            trailingIcon: nil,
            mainText: Text(uploadDate, style: .date),
            caption: Text("Uploaded \(uploadDate, style: .relative) ago")
        )
    }
}

private struct SourceLine: View {
    let isFileCreatedByUploader: Bool
    let sourceTextRaw: String?
    let sourceWikidataID: String?

    @State private var parsedDetails: SourceDetails?
    @State private var isParsingDetails = true


    private static let knownHosts = [
        "flickr.com", "geograph.org.uk", "geo.hlipp.de", "geo-en.hlipp.de",
    ]


    var body: some View {
        // TODO: handle long texts (eg. Bundesarchiv) with "show more" ?

        VStack {
            if isParsingDetails {
                ProgressView()
            } else {
                if isFileCreatedByUploader {
                    // TODO: distinguish between self-photographed and own

                    AttributionRow(
                        leadingIcon: Image(systemName: "document"),
                        trailingIcon: nil,
                        mainText: Text("Own Work"),
                        mainFontWeight: .regular,
                        caption: Text("Source")
                    )
                } else if let parsedDetails {
                    if parsedDetails.links.isEmpty {
                        DisclosureGroup {
                            Text(parsedDetails.cleanPlaintext)
                        } label: {
                            AttributionRow(
                                leadingIcon: Image(systemName: "document"),
                                trailingIcon: nil,
                                mainText: Text(parsedDetails.cleanPlaintext),
                                mainFontWeight: .regular,
                                caption: Text("Source")
                            )
                        }
                    } else if parsedDetails.links.count == 1, let link = parsedDetails.links.first {
                        Link(destination: link.url) {

                            let caption =
                                if (link.text?.isEmpty ?? true) || link.text == link.url.absoluteString {
                                    Text("Source")
                                } else {
                                    Text("Source · \(link.url.simplifiedDisplayString)")
                                }

                            AttributionRow(
                                leadingIcon: Image(systemName: "link"),
                                trailingIcon: Image(systemName: "arrow.up.right"),
                                mainText: Text(parsedDetails.cleanPlaintext),
                                mainFontWeight: .regular,
                                caption: caption
                            )
                        }

                    } else if parsedDetails.links.count >= 2, let sourceTextRaw, let attributedString = AttributedStringCache.shared[sourceTextRaw] {
                        DisclosureGroup {
                            Text(attributedString)
                                .textSelection(.enabled)
                        } label: {
                            AttributionRow(
                                leadingIcon: Image(systemName: "document"),
                                trailingIcon: nil,
                                mainText: Text(parsedDetails.cleanPlaintext),
                                mainFontWeight: .regular,
                                caption: Text("Source")
                            )
                        }
                    }
                } else {
                    Text("Unknown")
                }

            }

        }
        .animation(.default, value: parsedDetails)
        .task {
            defer { isParsingDetails = false }
            guard !isFileCreatedByUploader else { return }
            guard let sourceTextRaw else { return }
            do {
                parsedDetails = try await DataDetection.extractSourceDetails(fromRawSourceText: sourceTextRaw)
            } catch {
                logger.error("Failed to parse source/credit details \(error)")
            }
        }
    }
}


private struct UploaderLineLabel: View {
    let username: String

    var body: some View {

        HStack {
            Image(.customPersonBadgeArrowUp)
                .padding()
                .background(.ultraThinMaterial, in: .circle)


            VStack(alignment: .leading) {
                Text(username)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                Text("Uploader")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
        }

    }
}

private struct AuthorLineLabel: View {
    let name: String?
    var isFileCreatedByUploader: Bool

    var body: some View {
        let caption = isFileCreatedByUploader ? Text("Author and uploader") : Text("Author")

        AttributionRow(
            leadingIcon: Image(systemName: "person"),
            trailingIcon: Image(systemName: "info.circle"),
            mainText: Text(name ?? "Unknown"),
            caption: caption
        )
    }
}


struct AttributionRow<Icon: View>: View {
    let leadingIcon: Icon
    let trailingIcon: Image?
    let mainText: Text
    var mainFontWeight: Font.Weight = .medium
    let caption: Text?

    var body: some View {
        HStack {

            leadingIcon
                .padding()
                .background(.ultraThinMaterial, in: .circle)

            VStack(alignment: .leading) {
                mainText
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)
                    .fontWeight(mainFontWeight)

                if let caption {
                    caption
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .allowsTightening(true)
                        .multilineTextAlignment(.leading)
                }
            }

            Spacer(minLength: 0)

            if let trailingIcon {
                trailingIcon
            }
        }
    }
}


#Preview(traits: .previewEnvironment) {
    VStack {
        AttributionDetailView(mediaFile: .makeRandomUploaded(id: "1", .squareImage))
            .padding()
    }
}
