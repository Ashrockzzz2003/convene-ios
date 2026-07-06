//
//  Vertical.swift
//  convene
//
//  App-wide verticals used to categorize venues and related data.
//

import SwiftUI

enum Vertical: String, Codable, CaseIterable, Identifiable {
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
        case .hall: Color(red: 0.25, green: 0.47, blue: 0.85)
        case .transport: Color(red: 0.95, green: 0.55, blue: 0.15)
        case .pr: Color(red: 0.85, green: 0.25, blue: 0.55)
        case .design: Color(red: 0.60, green: 0.35, blue: 0.90)
        case .finance: Color(red: 0.15, green: 0.65, blue: 0.45)
        case .food: Color(red: 0.90, green: 0.35, blue: 0.25)
        case .sponsor: Color(red: 0.85, green: 0.70, blue: 0.15)
        case .misc: Color(red: 0.45, green: 0.50, blue: 0.55)
        case .all: Color.conveneAccent
        }
    }
}
