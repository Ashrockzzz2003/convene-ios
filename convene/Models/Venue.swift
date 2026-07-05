//
//  Venue.swift
//  convene
//
//  Core venue model — mirrors the backend `Venue` table plus API-enriched
//  fields (latest status update, item count).
//

import Foundation

struct Venue: Identifiable, Equatable, Codable {
    let id: UUID
    let name: String
    let description: String?
    let venueType: Vertical?
    let isHidden: Bool
    let createdAt: Date
    let updatedAt: Date

    /// Latest status update returned by the API for quick display on cards.
    let latestStatusUpdate: VenueStatusUpdate?

    /// Count of related items for this vertical (tasks, hall events, routes, etc.).
    let itemCount: Int

    /// Finance items tied to this venue — every venue can have these regardless of type.
    let financeItemCount: Int

    /// Design tasks/assets tied to this venue — signage, branding, wayfinding, etc.
    let designItemCount: Int

    init(
        id: UUID = UUID(),
        name: String,
        description: String? = nil,
        venueType: Vertical? = nil,
        isHidden: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        latestStatusUpdate: VenueStatusUpdate? = nil,
        itemCount: Int = 0,
        financeItemCount: Int = 0,
        designItemCount: Int = 0
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.venueType = venueType
        self.isHidden = isHidden
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.latestStatusUpdate = latestStatusUpdate
        self.itemCount = itemCount
        self.financeItemCount = financeItemCount
        self.designItemCount = designItemCount
    }

    var vertical: Vertical { venueType ?? .misc }

    var countSummary: String {
        "\(itemCount) \(vertical.countLabel)"
    }

    var financeCountSummary: String {
        "\(financeItemCount) \(Vertical.finance.countLabel)"
    }

    var designCountSummary: String {
        "\(designItemCount) \(Vertical.design.countLabel)"
    }
}
