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
    func fetchVenues() async throws -> [Venue]
    func fetchUpcomingEvents() async throws -> [HubEventItem]
    func fetchVenueDetail(id: UUID) async throws -> VenueDetail
}

struct MockVenueService: VenueService {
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
}
