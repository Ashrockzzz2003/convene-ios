//
//  VenueStatusUpdate.swift
//  convene
//
//  A point-in-time status message for a venue. The API sends the latest one
//  alongside each venue for display on cards and detail screens.
//

import Foundation

struct VenueStatusUpdate: Identifiable, Equatable, Codable {
    let id: UUID
    let venueId: UUID
    let message: String
    let category: StatusUpdateCategory
    let createdAt: Date

    init(
        id: UUID = UUID(),
        venueId: UUID,
        message: String,
        category: StatusUpdateCategory = .info,
        createdAt: Date = .now
    ) {
        self.id = id
        self.venueId = venueId
        self.message = message
        self.category = category
        self.createdAt = createdAt
    }
}
