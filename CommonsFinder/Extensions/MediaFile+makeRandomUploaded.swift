//
//  TestImageType.swift
//  CommonsFinder
//
//  Created by Tom Brewe on 01.05.25.
//

import CommonsAPI
import Foundation
import UniformTypeIdentifiers

nonisolated extension MediaFile {

    static func makeRandomUploaded(
        id: MediaFile.ID,
        _ imageType: TestImageType,
        authorRaw: String? = "<a href=\"//commons.wikimedia.org/wiki/User:Arko\" title=\"User:Arko\">Artur Kong</a>",
        licenseUrl: URL? = URL(string: "http://creativecommons.org/publicdomain/zero/1.0/deed.en"),
        licenseShortName: String? = "CC BY-SA",
        usageTerms: String? = "Creative Commons Attribution ShareAlike",
        sourceTextRaw: String? = "Own"

    ) -> MediaFile {
        let date: Date = .init(timeIntervalSince1970: 3600 * Double(UInt.random(in: 1..<1234)))

        let caption: [LanguageString] = [
            .init("Lorem Ipsum Dolor Sitit in New York City, 1842", languageCode: "en"),
            .init("German localized paragraph: \(Lorem.paragraph)", languageCode: "de"),
        ]

        let fullDescriptions: [LanguageString] = [
            .init(
                "Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua. At vero eos et accusam et justo duo dolores et ea rebum. Stet clita kasd gubergren, no sea takimata sanctus est Lorem ipsum dolor sit amet. Lorem ipsum dolor sit amet, consetetur sadipscing elitr.\n Lorem ipsum dolor sit amet, consetetur sadipscing elitr, sed diam nonumy eirmod tempor invidunt ut labore et dolore magna aliquyam erat, sed diam voluptua.",
                languageCode: "en")
        ]

        let categories = ["Lorem Category", "Long name Category xyz Wiki Commons", "Short tags", "Short", "Location", "Something Else", "Random Things doing things in some city"]
        let statements: [WikidataClaim] = [.depicts(.earth), .depicts(.universe), .copyrightStatus(.copyrightedDedicatedToThePublicDomainByCopyrightHolder), .license(.CC_BY_SA_2_5)]
        let mimetype: String? = UTType(filenameExtension: imageType.rawValue.fileExtension())?.preferredMIMEType


        return MediaFile.init(
            id: id + String(Int64.random(in: 0..<Int64.max)),
            revid: Int.random(in: 100000...Int.max),
            name: id,
            url: imageType.url,
            descriptionURL: imageType.url,
            thumbURL: imageType.url,
            width: Int(2000 * (imageType.aspect ?? 1)),
            height: Int(2000 / (imageType.aspect ?? 1)),
            uploadDate: date,
            caption: caption,
            fullDescriptions: fullDescriptions,
            categories: categories,
            statements: statements,
            //            license: .draftSelectable.randomElement()!,
            mimeType: mimetype,
            username: "Testuser",
            fetchDate: Date.distantPast,
            parsedWikitextDateString: "before 2002",
            authorRaw: authorRaw,
            sourceTextRaw: sourceTextRaw,
            licenseShortName: licenseShortName,
            usageTerms: usageTerms,
            licenseURL: licenseUrl,
            attributionRaw: "Raw attribution / License Foo / 2002",
            attributionRequired: true
        )
    }
}

nonisolated enum TestImageType: String {
    case verticalImage = "https://upload.wikimedia.org/wikipedia/commons/4/41/Vertical_panorama_-_Prescott_%2821174589204%29.jpg"
    case horizontalImage = "https://upload.wikimedia.org/wikipedia/commons/9/97/Banner_wikigap2023_1.jpg"
    case squareImage = "https://upload.wikimedia.org/wikipedia/commons/d/d1/CommonsAppTest_3.jpg"

    var url: URL { URL(string: rawValue)! }
}

nonisolated extension TestImageType {
    var aspect: Double? {
        switch self {
        case .verticalImage:
            0.2
        case .horizontalImage:
            // panorama
            32 / 9
        case .squareImage:
            1
        }
    }
}
