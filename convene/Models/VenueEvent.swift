//
//  VenueEvent.swift
//  convene
//

import Foundation

struct VenueEvent: Identifiable, Equatable, Codable {
    let id: UUID
    let venueId: UUID
    let name: String
    let description: String?
    let startTime: Date?
    let endTime: Date?
    let speakerCount: Int
    let statusSummary: String

    init(
        id: UUID = UUID(),
        venueId: UUID,
        name: String,
        description: String? = nil,
        startTime: Date? = nil,
        endTime: Date? = nil,
        speakerCount: Int = 0,
        statusSummary: String = "No status update yet"
    ) {
        self.id = id
        self.venueId = venueId
        self.name = name
        self.description = description
        self.startTime = startTime
        self.endTime = endTime
        self.speakerCount = speakerCount
        self.statusSummary = statusSummary
    }
}
