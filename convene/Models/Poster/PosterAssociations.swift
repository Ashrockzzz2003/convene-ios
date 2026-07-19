//
//  PosterAssociations.swift
//  convene
//
//  Lightweight venue/event references embedded in a poster so the Posters
//  tab can render associations without loading the full venue domain.
//

import Foundation

struct PosterVenueRef: Identifiable, Equatable, Hashable, Codable {
    let id: UUID
    let name: String
    let venueType: Vertical?

    init(id: UUID, name: String, venueType: Vertical? = nil) {
        self.id = id
        self.name = name
        self.venueType = venueType
    }
}

struct PosterEventRef: Identifiable, Equatable, Hashable, Codable {
    let id: UUID
    let venueId: UUID
    let name: String
    let startTime: Date?

    init(id: UUID, venueId: UUID, name: String, startTime: Date? = nil) {
        self.id = id
        self.venueId = venueId
        self.name = name
        self.startTime = startTime
    }
}
