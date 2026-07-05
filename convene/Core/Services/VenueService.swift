//
//  VenueService.swift
//  convene
//
//  Abstraction over venue fetching. Swap `MockVenueService` for a real API
//  client once the backend is wired up.
//

import Foundation

protocol VenueService: Sendable {
    func fetchVenues() async throws -> [Venue]
}

struct MockVenueService: VenueService {
    func fetchVenues() async throws -> [Venue] {
        try await Task.sleep(for: .milliseconds(600))

        let hallId = UUID()
        let transportId = UUID()
        let foodId = UUID()
        let sponsorId = UUID()

        return [
            Venue(
                id: hallId,
                name: "Main Auditorium",
                description: "Primary hall for keynotes and plenary sessions.",
                venueType: .hall,
                latestStatusUpdate: VenueStatusUpdate(
                    venueId: hallId,
                    message: "Final banner install in progress at the main entrance.",
                    createdAt: .now.addingTimeInterval(-4_200)
                ),
                itemCount: 14,
                financeItemCount: 9,
                designItemCount: 11
            ),
            Venue(
                id: transportId,
                name: "Campus Shuttle Loop",
                description: "Guest pickup and drop-off across all blocks.",
                venueType: .transport,
                latestStatusUpdate: VenueStatusUpdate(
                    venueId: transportId,
                    message: "Route B delayed 10 min — rerouting via Gate 3.",
                    createdAt: .now.addingTimeInterval(-900)
                ),
                itemCount: 6,
                financeItemCount: 4,
                designItemCount: 3
            ),
            Venue(
                id: foodId,
                name: "Food Court A",
                description: "Multi-cuisine stalls and beverage counters.",
                venueType: .food,
                latestStatusUpdate: VenueStatusUpdate(
                    venueId: foodId,
                    message: "Lunch service started — 3 stalls still setting up.",
                    createdAt: .now.addingTimeInterval(-3_600)
                ),
                itemCount: 22,
                financeItemCount: 18,
                designItemCount: 6
            ),
            Venue(
                id: sponsorId,
                name: "Platinum Lounge",
                description: "Exclusive sponsor meet-and-greet space.",
                venueType: .sponsor,
                latestStatusUpdate: VenueStatusUpdate(
                    venueId: sponsorId,
                    message: "VIP check-in open. Welcome kits restocked.",
                    createdAt: .now.addingTimeInterval(-600)
                ),
                itemCount: 8,
                financeItemCount: 12,
                designItemCount: 5
            ),
        ]
    }
}
