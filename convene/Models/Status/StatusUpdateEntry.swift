//
//  StatusUpdateEntry.swift
//  convene
//

import Foundation

nonisolated enum StatusTarget: Hashable, Codable, Sendable {
    case venue(UUID)
    case event(UUID)
    case transport(UUID)
    case procurement(UUID)
    case bill(UUID)
    case accommodationPool(UUID)
    case accommodationRoom(UUID)
    case poster(UUID)
    case staffAssignment(UUID)

    var id: UUID {
        switch self {
        case .venue(let id), .event(let id), .transport(let id),
             .procurement(let id), .bill(let id),
             .accommodationPool(let id), .accommodationRoom(let id),
             .poster(let id), .staffAssignment(let id):
            id
        }
    }

    var entityName: String {
        switch self {
        case .venue: "Venue"
        case .event: "Event"
        case .transport: "Transport"
        case .procurement: "Procurement"
        case .bill: "Bill"
        case .accommodationPool: "Stay pool"
        case .accommodationRoom: "Stay room"
        case .poster: "Poster"
        case .staffAssignment: "Staff assignment"
        }
    }
}

nonisolated enum StatusUpdateSource: String, Codable, CaseIterable, Sendable {
    case manual = "MANUAL"
    case aiGenerated = "AI_GENERATED"

    var displayName: String {
        switch self {
        case .manual: "Manual"
        case .aiGenerated: "AI-generated"
        }
    }
}

nonisolated struct StatusUpdateEntry: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var target: StatusTarget
    var message: String
    var category: StatusUpdateCategory
    var source: StatusUpdateSource
    var authorName: String?
    let createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        target: StatusTarget,
        message: String,
        category: StatusUpdateCategory = .info,
        source: StatusUpdateSource = .manual,
        authorName: String? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.target = target
        self.message = message
        self.category = category
        self.source = source
        self.authorName = authorName
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
