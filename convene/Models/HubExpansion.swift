//
//  HubExpansion.swift
//  convene
//
//  Shared Hub routing and seed helpers for status timelines.
//

import Foundation

enum HubRoute: Hashable {
    case venue(UUID)
    case event(HubEventItem)
    case allVenues
    case allEvents
    case venueTimeline(UUID, String)
    case eventTimeline(HubEventItem)
    case notify(HubScope)
}

enum HubScope: Hashable {
    case venue(UUID, String)
    case event(UUID, String)

    var title: String {
        switch self {
        case .venue(_, let name), .event(_, let name): name
        }
    }
}

struct OperationalStatus: Identifiable, Hashable {
    enum Source: String, Hashable {
        case ai = "AI summary"
        case manual = "Manual update"
    }

    let id: UUID
    let message: String
    let source: Source
    let createdAt: Date
}

enum MockHubOperations {
    static func venueTimeline(for detail: VenueDetail) -> [OperationalStatus] {
        timeline(
            summary: detail.statusUpdatesSummary,
            latest: detail.venue.latestStatusUpdate?.createdAt
        )
    }

    static func eventTimeline(for event: VenueEvent) -> [OperationalStatus] {
        timeline(
            summary: event.statusSummary,
            latest: event.startTime?.addingTimeInterval(-3_600)
        )
    }

    static func timeline(summary: String, latest: Date?) -> [OperationalStatus] {
        [
            OperationalStatus(
                id: UUID(),
                message: summary,
                source: .ai,
                createdAt: latest ?? .now.addingTimeInterval(-900)
            ),
            OperationalStatus(
                id: UUID(),
                message: "Team leads checked in and readiness review completed.",
                source: .manual,
                createdAt: .now.addingTimeInterval(-10_800)
            ),
            OperationalStatus(
                id: UUID(),
                message: "Initial operating plan published.",
                source: .manual,
                createdAt: .now.addingTimeInterval(-86_400)
            ),
        ]
    }
}
