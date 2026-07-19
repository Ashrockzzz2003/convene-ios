//
//  VenueService.swift
//  convene
//

import Foundation

enum VenueServiceError: LocalizedError {
    case venueNotFound

    var errorDescription: String? {
        switch self {
        case .venueNotFound: "This venue could not be found."
        }
    }
}

protocol VenueService: Sendable {
    func fetchSampleVenues(limit: Int) async throws -> [Venue]
    func fetchVenues() async throws -> [Venue]
    func fetchUpcomingEvents() async throws -> [HubEventItem]
    func fetchVenueDetail(id: UUID) async throws -> VenueDetail
    func fetchVenueStaff(id: UUID) async throws -> [StaffAllotment]
    func fetchVenueFinance(id: UUID) async throws -> [ProcurementItem]
    func fetchVenueStatusUpdates(id: UUID) async throws -> [StatusUpdateEntry]
    func fetchVenueEvents(id: UUID) async throws -> [VenueEvent]
}

struct MockVenueService: VenueService {
    func fetchSampleVenues(limit: Int = 5) async throws -> [Venue] {
        try await Task.sleep(for: .milliseconds(220))
        return Array(MockVenueCatalog.allVenues().prefix(limit))
    }

    func fetchVenues() async throws -> [Venue] {
        try await Task.sleep(for: .milliseconds(600))
        return MockVenueCatalog.allVenues()
    }

    func fetchUpcomingEvents() async throws -> [HubEventItem] {
        try await Task.sleep(for: .milliseconds(500))
        return MockVenueCatalog.allEvents()
    }

    func fetchVenueDetail(id: UUID) async throws -> VenueDetail {
        try await Task.sleep(for: .milliseconds(400))
        guard let detail = MockVenueCatalog.detail(for: id) else {
            throw VenueServiceError.venueNotFound
        }
        return detail
    }

    func fetchVenueStaff(id: UUID) async throws -> [StaffAllotment] {
        (try await detail(id)).staffAllotments
    }

    func fetchVenueFinance(id: UUID) async throws -> [ProcurementItem] {
        (try await detail(id)).procurements
    }

    func fetchVenueStatusUpdates(id: UUID) async throws -> [StatusUpdateEntry] {
        let detail = try await detail(id)
        return MockHubOperations.venueTimeline(for: detail).map { status in
            StatusUpdateEntry(
                id: status.id,
                target: .venue(id),
                message: status.message,
                category: .info,
                source: status.source == .ai ? .aiGenerated : .manual,
                authorName: status.source == .manual ? "Venue team" : nil,
                createdAt: status.createdAt,
                updatedAt: status.createdAt
            )
        }
    }

    func fetchVenueEvents(id: UUID) async throws -> [VenueEvent] {
        (try await detail(id)).events
    }

    private func detail(_ id: UUID) async throws -> VenueDetail {
        try await Task.sleep(for: .milliseconds(180))
        guard let detail = MockVenueCatalog.detail(for: id) else {
            throw VenueServiceError.venueNotFound
        }
        return detail
    }
}
