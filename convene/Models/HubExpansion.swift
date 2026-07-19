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
    enum Source: String, Hashable { case ai = "AI summary", manual = "Manual update" }
    let id: UUID
    let message: String
    let source: Source
    let createdAt: Date
}

struct FinanceSnapshot: Hashable {
    let budgetPaise: Int
    let spentPaise: Int
    let pendingPaise: Int
}

struct VenueOperations: Hashable {
    let sponsor: String?
    let foodServing: String?
    let menu: [String]
    let staffCounts: [String: Int]
    let finance: FinanceSnapshot
    let timeline: [OperationalStatus]
}

struct EventOperations: Hashable {
    let attendeeCount: Int
    let staffCounts: [String: Int]
    let cabStatus: String
    let accommodationStatus: String
    let posterSummary: String
    let finance: FinanceSnapshot
    let timeline: [OperationalStatus]
}

struct SentNotification: Identifiable, Hashable {
    let id: UUID
    let scope: HubScope
    let message: String
    let sentAt: Date
}

enum MockHubOperations {
    static func venue(_ detail: VenueDetail) -> VenueOperations {
        let venue = detail.venue
        let sponsor = venue.vertical == .sponsor ? "Platinum partner · Northstar Labs" : nil
        let serving = venue.vertical == .food ? "Lunch serving · 1,240 / 1,800 meals" : nil
        return VenueOperations(
            sponsor: sponsor,
            foodServing: serving,
            menu: venue.vertical == .food ? ["South Indian", "North Indian", "Beverages", "Desserts"] : [],
            staffCounts: Dictionary(grouping: detail.staffAllotments, by: { $0.type.displayName }).mapValues(\.count),
            finance: FinanceSnapshot(
                budgetPaise: max(venue.financeItemCount, 1) * 250_000,
                spentPaise: detail.procurements.reduce(0) { $0 + $1.amountPaise },
                pendingPaise: detail.procurements.filter { !$0.isApproved }.reduce(0) { $0 + $1.amountPaise }
            ),
            timeline: timeline(summary: detail.statusUpdatesSummary, latest: venue.latestStatusUpdate?.createdAt)
        )
    }

    static func event(_ event: VenueEvent) -> EventOperations {
        EventOperations(
            attendeeCount: 180 + event.speakerCount * 45,
            staffCounts: ["Operations": 8, "Hospitality": 4, "AV": 3],
            cabStatus: "\(max(event.speakerCount - 1, 0))/\(event.speakerCount) speaker rides confirmed",
            accommodationStatus: "\(event.speakerCount)/\(event.speakerCount) rooms confirmed",
            posterSummary: "2 approved · 1 awaiting review",
            finance: FinanceSnapshot(budgetPaise: 1_200_000, spentPaise: 735_000, pendingPaise: 165_000),
            timeline: timeline(summary: event.statusSummary, latest: event.startTime?.addingTimeInterval(-3_600))
        )
    }

    private static func timeline(summary: String, latest: Date?) -> [OperationalStatus] {
        [
            OperationalStatus(id: UUID(), message: summary, source: .ai, createdAt: latest ?? .now.addingTimeInterval(-900)),
            OperationalStatus(id: UUID(), message: "Team leads checked in and readiness review completed.", source: .manual, createdAt: .now.addingTimeInterval(-10_800)),
            OperationalStatus(id: UUID(), message: "Initial operating plan published.", source: .manual, createdAt: .now.addingTimeInterval(-86_400))
        ]
    }
}
