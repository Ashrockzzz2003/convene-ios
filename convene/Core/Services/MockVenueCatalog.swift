//
//  MockVenueCatalog.swift
//  convene
//
//  Stable mock IDs and detail payloads so list → detail navigation works.
//

import Foundation

enum MockVenueCatalog {
    static let hallId = UUID(uuidString: "A1000001-0000-4000-8000-000000000001")!
    static let transportId = UUID(uuidString: "A1000002-0000-4000-8000-000000000002")!
    static let foodId = UUID(uuidString: "A1000003-0000-4000-8000-000000000003")!
    static let sponsorId = UUID(uuidString: "A1000004-0000-4000-8000-000000000004")!

    static func allVenues() -> [Venue] {
        details.map(\.venue)
    }

    static func detail(for id: UUID) -> VenueDetail? {
        details.first { $0.venue.id == id }
    }

    private static let details: [VenueDetail] = [
        hallDetail,
        transportDetail,
        foodDetail,
        sponsorDetail,
    ]

    private static var hallDetail: VenueDetail {
        let events = [
            VenueEvent(
                id: UUID(uuidString: "E1000001-0000-4000-8000-000000000001")!,
                venueId: hallId,
                name: "Opening Keynote",
                description: "Conference kickoff with keynote speakers.",
                startTime: .now.addingTimeInterval(3_600),
                endTime: .now.addingTimeInterval(10_800),
                speakerCount: 3,
                statusSummary: "Sound check complete"
            ),
            VenueEvent(
                id: UUID(uuidString: "E1000002-0000-4000-8000-000000000002")!,
                venueId: hallId,
                name: "Workshop Block A",
                description: "Parallel technical workshops.",
                startTime: .now.addingTimeInterval(14_400),
                endTime: .now.addingTimeInterval(21_600),
                speakerCount: 5,
                statusSummary: "Seating layout in progress"
            ),
            VenueEvent(
                id: UUID(uuidString: "E1000003-0000-4000-8000-000000000003")!,
                venueId: hallId,
                name: "Closing Ceremony",
                startTime: .now.addingTimeInterval(86_400),
                endTime: .now.addingTimeInterval(90_000),
                speakerCount: 2,
                statusSummary: "No status update yet"
            ),
        ]

        return VenueDetail(
            venue: Venue(
                id: hallId,
                name: "Main Auditorium",
                description: "Primary hall for keynotes and plenary sessions.",
                venueType: .hall,
                latestStatusUpdate: VenueStatusUpdate(
                    venueId: hallId,
                    message: "Final banner install in progress at the main entrance.",
                    category: .warning,
                    createdAt: .now.addingTimeInterval(-4_200)
                ),
                itemCount: events.count,
                financeItemCount: 9,
                designItemCount: 11
            ),
            statusUpdatesSummary: "Final banner install in progress at the main entrance.",
            events: events,
            staffAllotments: hallStaff,
            procurements: hallProcurements,
            designAssets: hallDesign
        )
    }

    private static var transportDetail: VenueDetail {
        VenueDetail(
            venue: Venue(
                id: transportId,
                name: "Campus Shuttle Loop",
                description: "Guest pickup and drop-off across all blocks.",
                venueType: .transport,
                latestStatusUpdate: VenueStatusUpdate(
                    venueId: transportId,
                    message: "Route B delayed 10 min — rerouting via Gate 3.",
                    category: .warning,
                    createdAt: .now.addingTimeInterval(-900)
                ),
                itemCount: 6,
                financeItemCount: 4,
                designItemCount: 3
            ),
            statusUpdatesSummary: "Route B delayed 10 min — rerouting via Gate 3.",
            events: [],
            staffAllotments: transportStaff,
            procurements: transportProcurements,
            designAssets: transportDesign
        )
    }

    private static var foodDetail: VenueDetail {
        VenueDetail(
            venue: Venue(
                id: foodId,
                name: "Food Court A",
                description: "Multi-cuisine stalls and beverage counters.",
                venueType: .food,
                latestStatusUpdate: VenueStatusUpdate(
                    venueId: foodId,
                    message: "Lunch service started — 3 stalls still setting up.",
                    category: .info,
                    createdAt: .now.addingTimeInterval(-3_600)
                ),
                itemCount: 22,
                financeItemCount: 18,
                designItemCount: 6
            ),
            statusUpdatesSummary: "Lunch service started — 3 stalls still setting up.",
            events: [],
            staffAllotments: foodStaff,
            procurements: foodProcurements,
            designAssets: foodDesign
        )
    }

    private static var sponsorDetail: VenueDetail {
        VenueDetail(
            venue: Venue(
                id: sponsorId,
                name: "Platinum Lounge",
                description: "Exclusive sponsor meet-and-greet space.",
                venueType: .sponsor,
                latestStatusUpdate: VenueStatusUpdate(
                    venueId: sponsorId,
                    message: "VIP check-in open. Welcome kits restocked.",
                    category: .info,
                    createdAt: .now.addingTimeInterval(-600)
                ),
                itemCount: 8,
                financeItemCount: 12,
                designItemCount: 5
            ),
            statusUpdatesSummary: "VIP check-in open. Welcome kits restocked.",
            events: [],
            staffAllotments: sponsorStaff,
            procurements: sponsorProcurements,
            designAssets: sponsorDesign
        )
    }

    // MARK: - Staff

    private static var hallStaff: [StaffAllotment] {
        [
            StaffAllotment(
                id: UUID(uuidString: "51000001-0000-4000-8000-000000000001")!,
                venueId: hallId,
                title: "Stage Crew",
                description: "AV setup and stage management.",
                type: .hall,
                status: .ongoing,
                assigneeName: "Ravi K.",
                startTime: .now.addingTimeInterval(-7_200),
                endTime: .now.addingTimeInterval(21_600)
            ),
            StaffAllotment(
                id: UUID(uuidString: "51000002-0000-4000-8000-000000000002")!,
                venueId: hallId,
                title: "Usher Team",
                type: .hall,
                status: .upcoming,
                assigneeName: "Meera S.",
                startTime: .now.addingTimeInterval(1_800)
            ),
            StaffAllotment(
                id: UUID(uuidString: "51000003-0000-4000-8000-000000000003")!,
                venueId: hallId,
                title: "Registration Desk",
                type: .pr,
                status: .atRisk,
                assigneeName: nil,
                startTime: .now.addingTimeInterval(-900)
            ),
        ]
    }

    private static var transportStaff: [StaffAllotment] {
        [
            StaffAllotment(
                id: UUID(uuidString: "51000004-0000-4000-8000-000000000004")!,
                venueId: transportId,
                title: "Route A — Airport Pickup",
                type: .transport,
                status: .ongoing,
                assigneeName: "Driver: Amrita Fleet",
                startTime: .now.addingTimeInterval(-3_600)
            ),
            StaffAllotment(
                id: UUID(uuidString: "51000005-0000-4000-8000-000000000005")!,
                venueId: transportId,
                title: "Route B — Railway Station",
                type: .transport,
                status: .danger,
                assigneeName: "Red Taxi Co.",
                startTime: .now.addingTimeInterval(-1_800)
            ),
        ]
    }

    private static var foodStaff: [StaffAllotment] {
        [
            StaffAllotment(
                id: UUID(uuidString: "51000006-0000-4000-8000-000000000006")!,
                venueId: foodId,
                title: "Stall 1 — South Indian",
                type: .food,
                status: .ongoing,
                assigneeName: "Vendor Team A"
            ),
            StaffAllotment(
                id: UUID(uuidString: "51000007-0000-4000-8000-000000000007")!,
                venueId: foodId,
                title: "Stall 4 — Beverages",
                type: .food,
                status: .upcoming
            ),
        ]
    }

    private static var sponsorStaff: [StaffAllotment] {
        [
            StaffAllotment(
                id: UUID(uuidString: "51000008-0000-4000-8000-000000000008")!,
                venueId: sponsorId,
                title: "VIP Check-in",
                type: .sponsor,
                status: .ongoing,
                assigneeName: "Host Team"
            ),
        ]
    }

    // MARK: - Procurements

    private static var hallProcurements: [ProcurementItem] {
        [
            ProcurementItem(
                id: UUID(uuidString: "70100001-0000-4000-8000-000000000001")!,
                venueId: hallId,
                title: "AV cable extensions",
                amountPaise: 2_400_00,
                type: .hall,
                isApproved: false
            ),
            ProcurementItem(
                id: UUID(uuidString: "70100002-0000-4000-8000-000000000002")!,
                venueId: hallId,
                title: "Stage lighting gels",
                amountPaise: 850_00,
                type: .hall,
                isApproved: true
            ),
        ]
    }

    private static var transportProcurements: [ProcurementItem] {
        [
            ProcurementItem(
                id: UUID(uuidString: "70100003-0000-4000-8000-000000000003")!,
                venueId: transportId,
                title: "Fuel top-up — Route A",
                amountPaise: 3_500_00,
                type: .transport,
                isApproved: true
            ),
        ]
    }

    private static var foodProcurements: [ProcurementItem] {
        [
            ProcurementItem(
                id: UUID(uuidString: "70100004-0000-4000-8000-000000000004")!,
                venueId: foodId,
                title: "Disposable serveware",
                amountPaise: 12_000_00,
                type: .food,
                isApproved: false
            ),
        ]
    }

    private static var sponsorProcurements: [ProcurementItem] {
        [
            ProcurementItem(
                id: UUID(uuidString: "70100005-0000-4000-8000-000000000005")!,
                venueId: sponsorId,
                title: "Welcome kit refresh",
                amountPaise: 45_000_00,
                type: .sponsor,
                isApproved: true
            ),
        ]
    }

    // MARK: - Design

    private static var hallDesign: [DesignAsset] {
        [
            DesignAsset(
                id: UUID(uuidString: "D1000001-0000-4000-8000-000000000001")!,
                venueId: hallId,
                title: "Main entrance banner",
                posterType: "BANNER",
                isApproved: true
            ),
            DesignAsset(
                id: UUID(uuidString: "D1000002-0000-4000-8000-000000000002")!,
                venueId: hallId,
                title: "Stage backdrop",
                posterType: "FLEX",
                isApproved: false
            ),
        ]
    }

    private static var transportDesign: [DesignAsset] {
        [
            DesignAsset(
                id: UUID(uuidString: "D1000003-0000-4000-8000-000000000003")!,
                venueId: transportId,
                title: "Shuttle route map",
                posterType: "STANDEE",
                isApproved: true
            ),
        ]
    }

    private static var foodDesign: [DesignAsset] {
        [
            DesignAsset(
                id: UUID(uuidString: "D1000004-0000-4000-8000-000000000004")!,
                venueId: foodId,
                title: "Menu board — Stall row",
                posterType: "BANNER",
                isApproved: true
            ),
        ]
    }

    private static var sponsorDesign: [DesignAsset] {
        [
            DesignAsset(
                id: UUID(uuidString: "D1000005-0000-4000-8000-000000000005")!,
                venueId: sponsorId,
                title: "Platinum lounge signage",
                posterType: "FLEX",
                isApproved: true
            ),
        ]
    }
}
