//
//  Vertical.swift
//  convene
//
//  App-wide verticals used to categorize venues and related data.
//

import SwiftUI

nonisolated enum Vertical: String, Codable, CaseIterable, Identifiable, Sendable {
    case hall = "HALL"
    case transport = "TRANSPORT"
    case pr = "PR"
    case design = "DESIGN"
    case finance = "FINANCE"
    case food = "FOOD"
    case sponsor = "SPONSOR"
    case misc = "MISC"
    case all = "ALL"

    /// Verticals that represent a venue's primary type. Finance and design items
    /// attach to any venue but are not venue categories themselves.
    /// Transport is an operational vertical (routes, pickups) — not a venue.
    static let venueTypes: [Vertical] = [
        .hall, .pr, .food, .sponsor, .misc,
    ]

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .hall: "Hall"
        case .transport: "Transport"
        case .pr: "PR"
        case .design: "Design"
        case .finance: "Finance"
        case .food: "Food"
        case .sponsor: "Sponsor"
        case .misc: "Misc"
        case .all: "All"
        }
    }

    /// Plural label for the count badge shown on venue cards.
    var countLabel: String {
        switch self {
        case .hall: "Hall Events"
        case .transport: "Routes"
        case .pr: "PR Tasks"
        case .design: "Design Tasks"
        case .finance: "Finance Items"
        case .food: "Menu Items"
        case .sponsor: "Sponsors"
        case .misc: "Tasks"
        case .all: "Tasks"
        }
    }

    var systemImage: String {
        switch self {
        case .hall: "building.2.fill"
        case .transport: "truck.box.fill"
        case .pr: "megaphone.fill"
        case .design: "paintbrush.fill"
        case .finance: "indianrupeesign.circle.fill"
        case .food: "fork.knife"
        case .sponsor: "star.circle.fill"
        case .misc: "square.grid.2x2.fill"
        case .all: "square.stack.3d.up.fill"
        }
    }

    var tint: Color {
        switch self {
        case .hall: .googleBlue
        case .transport: .googleYellow
        case .pr: .googleRed
        case .design: Color(red: 0.400, green: 0.616, blue: 0.965) // lighter Google blue
        case .finance: .googleGreen
        case .food: .googleRed
        case .sponsor: .googleYellow
        case .misc: Color.conveneTextSecondary
        case .all: Color.conveneAccent
        }
    }
}
