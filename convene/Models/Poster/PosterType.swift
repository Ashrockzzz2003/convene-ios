//
//  PosterType.swift
//  convene
//
//  Structured poster categories — evolves the free-form `DesignAsset.posterType`
//  string into a typed enum with display metadata.
//

import SwiftUI

enum PosterType: String, Codable, CaseIterable, Identifiable, Hashable {
    case banner = "BANNER"
    case flex = "FLEX"
    case standee = "STANDEE"
    case backdrop = "BACKDROP"
    case digitalDisplay = "DIGITAL_DISPLAY"
    case socialMedia = "SOCIAL_MEDIA"
    case badge = "BADGE"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .banner: "Banner"
        case .flex: "Flex"
        case .standee: "Standee"
        case .backdrop: "Backdrop"
        case .digitalDisplay: "Digital Display"
        case .socialMedia: "Social Media"
        case .badge: "Badge"
        }
    }

    var systemImage: String {
        switch self {
        case .banner: "flag.fill"
        case .flex: "rectangle.ratio.16.to.9.fill"
        case .standee: "person.crop.rectangle.stack.fill"
        case .backdrop: "photo.artframe"
        case .digitalDisplay: "tv.fill"
        case .socialMedia: "square.and.arrow.up.circle.fill"
        case .badge: "lanyardcard.fill"
        }
    }

    var tint: Color {
        switch self {
        case .banner: .googleBlue
        case .flex: .googleGreen
        case .standee: .googleYellow
        case .backdrop: .googleRed
        case .digitalDisplay: Color(red: 0.400, green: 0.616, blue: 0.965)
        case .socialMedia: .googleGreen
        case .badge: .googleYellow
        }
    }

    /// Short guidance shown in the create/edit form.
    var formHint: String {
        switch self {
        case .banner: "Wide-format print for entrances and stages."
        case .flex: "Large flex sheet for outdoor frames."
        case .standee: "Free-standing roll-up display."
        case .backdrop: "Stage or press-wall backdrop."
        case .digitalDisplay: "Screen artwork for venue displays."
        case .socialMedia: "Square/vertical artwork for social posts."
        case .badge: "Attendee and staff badge artwork."
        }
    }
}
