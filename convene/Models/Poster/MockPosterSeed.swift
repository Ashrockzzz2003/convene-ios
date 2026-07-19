//
//  MockPosterSeed.swift
//  convene
//
//  Stable seed data for the mock poster store. IDs are fixed so
//  list → detail navigation and previews stay deterministic across runs.
//  Venue IDs intentionally match `MockVenueCatalog` so poster associations
//  line up with the rest of the mock app.
//

import Foundation

enum MockPosterSeed {
    // MARK: - Stable IDs

    static let entranceBannerId = UUID(uuidString: "F1000001-0000-4000-8000-000000000001")!
    static let stageBackdropId = UUID(uuidString: "F1000002-0000-4000-8000-000000000002")!
    static let pressBackdropId = UUID(uuidString: "F1000003-0000-4000-8000-000000000003")!
    static let menuBoardId = UUID(uuidString: "F1000004-0000-4000-8000-000000000004")!
    static let loungeSignageId = UUID(uuidString: "F1000005-0000-4000-8000-000000000005")!
    static let workshopStandeeId = UUID(uuidString: "F1000006-0000-4000-8000-000000000006")!
    static let closingSocialId = UUID(uuidString: "F1000007-0000-4000-8000-000000000007")!

    static let keynoteEventId = UUID(uuidString: "E1000001-0000-4000-8000-000000000001")!
    static let workshopEventId = UUID(uuidString: "E1000002-0000-4000-8000-000000000002")!
    static let closingEventId = UUID(uuidString: "E1000003-0000-4000-8000-000000000003")!

    // MARK: - Associations

    static let venueRefs: [PosterVenueRef] = [
        PosterVenueRef(id: MockVenueCatalog.hallId, name: "Main Auditorium", venueType: .hall),
        PosterVenueRef(id: MockVenueCatalog.prId, name: "Media & Press Center", venueType: .pr),
        PosterVenueRef(id: MockVenueCatalog.foodId, name: "Food Court A", venueType: .food),
        PosterVenueRef(id: MockVenueCatalog.sponsorId, name: "Platinum Lounge", venueType: .sponsor),
    ]

    static let eventRefs: [PosterEventRef] = [
        PosterEventRef(
            id: keynoteEventId,
            venueId: MockVenueCatalog.hallId,
            name: "Opening Keynote",
            startTime: .now.addingTimeInterval(3_600)
        ),
        PosterEventRef(
            id: workshopEventId,
            venueId: MockVenueCatalog.hallId,
            name: "Workshop Block A",
            startTime: .now.addingTimeInterval(14_400)
        ),
        PosterEventRef(
            id: closingEventId,
            venueId: MockVenueCatalog.hallId,
            name: "Closing Ceremony",
            startTime: .now.addingTimeInterval(86_400)
        ),
    ]

    private static var hallRef: PosterVenueRef { venueRefs[0] }
    private static var prRef: PosterVenueRef { venueRefs[1] }
    private static var foodRef: PosterVenueRef { venueRefs[2] }
    private static var sponsorRef: PosterVenueRef { venueRefs[3] }

    // MARK: - Posters

    static var posters: [Poster] {
        [
            Poster(
                id: entranceBannerId,
                title: "Main entrance banner",
                details: "Welcome banner across the main gate arch. Needs venue map QR in the corner.",
                posterType: .banner,
                status: .approved,
                venue: hallRef,
                currentVersion: 2,
                attachments: [
                    PosterAttachment(
                        id: UUID(uuidString: "FA000001-0000-4000-8000-000000000001")!,
                        fileName: "entrance-banner-v1.png",
                        kind: .image,
                        fileSizeBytes: 4_812_300,
                        pixelWidth: 7200,
                        pixelHeight: 2400,
                        version: 1,
                        uploadedBy: "Anita R.",
                        uploadedAt: .now.addingTimeInterval(-172_800)
                    ),
                    PosterAttachment(
                        id: UUID(uuidString: "FA000002-0000-4000-8000-000000000002")!,
                        fileName: "entrance-banner-v2-final.pdf",
                        kind: .pdf,
                        fileSizeBytes: 11_204_560,
                        pixelWidth: 7200,
                        pixelHeight: 2400,
                        version: 2,
                        uploadedBy: "Anita R.",
                        uploadedAt: .now.addingTimeInterval(-86_400)
                    ),
                ],
                requestedBy: "Ops Desk",
                assignedDesigner: "Anita R.",
                dueDate: .now.addingTimeInterval(-43_200),
                createdAt: .now.addingTimeInterval(-259_200),
                updatedAt: .now.addingTimeInterval(-3_600)
            ),
            Poster(
                id: stageBackdropId,
                title: "Keynote stage backdrop",
                details: "Full-width LED-safe backdrop behind the keynote stage.",
                posterType: .backdrop,
                status: .inReview,
                venue: hallRef,
                event: eventRefs[0],
                currentVersion: 1,
                attachments: [
                    PosterAttachment(
                        id: UUID(uuidString: "FA000003-0000-4000-8000-000000000003")!,
                        fileName: "keynote-backdrop-draft.svg",
                        kind: .vector,
                        fileSizeBytes: 902_144,
                        version: 1,
                        uploadedBy: "Dev P.",
                        uploadedAt: .now.addingTimeInterval(-21_600)
                    ),
                ],
                requestedBy: "Stage Crew",
                assignedDesigner: "Dev P.",
                dueDate: .now.addingTimeInterval(1_800),
                createdAt: .now.addingTimeInterval(-129_600),
                updatedAt: .now.addingTimeInterval(-7_200)
            ),
            Poster(
                id: pressBackdropId,
                title: "Press wall backdrop",
                details: "Sponsor-logo step-and-repeat wall for the media center.",
                posterType: .backdrop,
                status: .approved,
                venue: prRef,
                currentVersion: 1,
                attachments: [
                    PosterAttachment(
                        id: UUID(uuidString: "FA000004-0000-4000-8000-000000000004")!,
                        fileName: "press-wall-final.pdf",
                        kind: .pdf,
                        fileSizeBytes: 8_455_000,
                        pixelWidth: 4800,
                        pixelHeight: 2700,
                        version: 1,
                        uploadedBy: "Anita R.",
                        uploadedAt: .now.addingTimeInterval(-100_800)
                    ),
                ],
                requestedBy: "Comms Team A",
                assignedDesigner: "Anita R.",
                createdAt: .now.addingTimeInterval(-345_600),
                updatedAt: .now.addingTimeInterval(-90_000)
            ),
            Poster(
                id: menuBoardId,
                title: "Menu board — stall row",
                details: "Daily menu board covering all stalls in Food Court A.",
                posterType: .banner,
                status: .rejected,
                venue: foodRef,
                currentVersion: 1,
                attachments: [
                    PosterAttachment(
                        id: UUID(uuidString: "FA000005-0000-4000-8000-000000000005")!,
                        fileName: "menu-board-v1.png",
                        kind: .image,
                        fileSizeBytes: 2_310_450,
                        pixelWidth: 3600,
                        pixelHeight: 5400,
                        version: 1,
                        uploadedBy: "Dev P.",
                        uploadedAt: .now.addingTimeInterval(-50_400)
                    ),
                ],
                requestedBy: "Vendor Team A",
                assignedDesigner: "Dev P.",
                dueDate: .now.addingTimeInterval(10_800),
                rejectionReason: "Prices for stall 3 are outdated — please pull the latest sheet.",
                createdAt: .now.addingTimeInterval(-115_200),
                updatedAt: .now.addingTimeInterval(-14_400)
            ),
            Poster(
                id: loungeSignageId,
                title: "Platinum lounge signage",
                details: "Wayfinding and door signage set for the sponsor lounge.",
                posterType: .flex,
                status: .draft,
                venue: sponsorRef,
                currentVersion: 1,
                requestedBy: "Host Team",
                dueDate: .now.addingTimeInterval(129_600),
                createdAt: .now.addingTimeInterval(-28_800),
                updatedAt: .now.addingTimeInterval(-28_800)
            ),
            Poster(
                id: workshopStandeeId,
                title: "Workshop schedule standee",
                details: "Roll-up standee with the Block A workshop timetable.",
                posterType: .standee,
                status: .inReview,
                venue: hallRef,
                event: eventRefs[1],
                currentVersion: 2,
                attachments: [
                    PosterAttachment(
                        id: UUID(uuidString: "FA000006-0000-4000-8000-000000000006")!,
                        fileName: "workshop-standee-v1.png",
                        kind: .image,
                        fileSizeBytes: 1_845_200,
                        pixelWidth: 2400,
                        pixelHeight: 6000,
                        version: 1,
                        uploadedBy: "Anita R.",
                        uploadedAt: .now.addingTimeInterval(-64_800)
                    ),
                    PosterAttachment(
                        id: UUID(uuidString: "FA000007-0000-4000-8000-000000000007")!,
                        fileName: "workshop-standee-v2.png",
                        kind: .image,
                        fileSizeBytes: 1_998_760,
                        pixelWidth: 2400,
                        pixelHeight: 6000,
                        version: 2,
                        uploadedBy: "Anita R.",
                        uploadedAt: .now.addingTimeInterval(-10_800)
                    ),
                ],
                requestedBy: "Ops Desk",
                assignedDesigner: "Anita R.",
                dueDate: .now.addingTimeInterval(7_200),
                createdAt: .now.addingTimeInterval(-172_800),
                updatedAt: .now.addingTimeInterval(-10_800)
            ),
            Poster(
                id: closingSocialId,
                title: "Closing ceremony social post",
                details: "Square post announcing the closing ceremony livestream.",
                posterType: .socialMedia,
                status: .cancelled,
                venue: hallRef,
                event: eventRefs[2],
                currentVersion: 1,
                requestedBy: "Comms Team A",
                createdAt: .now.addingTimeInterval(-201_600),
                updatedAt: .now.addingTimeInterval(-172_800)
            ),
        ]
    }

    // MARK: - Comments

    static var commentsByPoster: [UUID: [PosterComment]] {
        [
            stageBackdropId: [
                PosterComment(
                    id: UUID(uuidString: "FC000001-0000-4000-8000-000000000001")!,
                    posterId: stageBackdropId,
                    version: 1,
                    authorName: "Stage Crew",
                    message: "Logo placement clashes with the LED strip — can it move up 200px?",
                    createdAt: .now.addingTimeInterval(-18_000)
                ),
            ],
            menuBoardId: [
                PosterComment(
                    id: UUID(uuidString: "FC000002-0000-4000-8000-000000000002")!,
                    posterId: menuBoardId,
                    version: 1,
                    authorName: "Vendor Team A",
                    message: "Stall 3 changed their combo pricing this morning.",
                    createdAt: .now.addingTimeInterval(-16_200)
                ),
            ],
            workshopStandeeId: [
                PosterComment(
                    id: UUID(uuidString: "FC000003-0000-4000-8000-000000000003")!,
                    posterId: workshopStandeeId,
                    version: 1,
                    authorName: "Ops Desk",
                    message: "Room numbers are missing for the afternoon sessions.",
                    createdAt: .now.addingTimeInterval(-43_200)
                ),
                PosterComment(
                    id: UUID(uuidString: "FC000004-0000-4000-8000-000000000004")!,
                    posterId: workshopStandeeId,
                    version: 2,
                    authorName: "Anita R.",
                    message: "Added room numbers and bumped the font size in v2.",
                    createdAt: .now.addingTimeInterval(-9_000)
                ),
            ],
        ]
    }

    // MARK: - Timeline

    static var timelineByPoster: [UUID: [PosterTimelineEntry]] {
        [
            entranceBannerId: [
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE000001-0000-4000-8000-000000000001")!,
                    posterId: entranceBannerId,
                    kind: .created,
                    message: "Poster requested for Main Auditorium.",
                    actorName: "Ops Desk",
                    occurredAt: .now.addingTimeInterval(-259_200)
                ),
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE000002-0000-4000-8000-000000000002")!,
                    posterId: entranceBannerId,
                    kind: .versionUploaded,
                    message: "v2 uploaded with the venue map QR.",
                    actorName: "Anita R.",
                    occurredAt: .now.addingTimeInterval(-86_400)
                ),
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE000003-0000-4000-8000-000000000003")!,
                    posterId: entranceBannerId,
                    kind: .statusChanged,
                    message: "Status changed from In Review to Approved.",
                    actorName: "Design Lead",
                    occurredAt: .now.addingTimeInterval(-3_600)
                ),
            ],
            stageBackdropId: [
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE000004-0000-4000-8000-000000000004")!,
                    posterId: stageBackdropId,
                    kind: .created,
                    message: "Poster requested for Main Auditorium.",
                    actorName: "Stage Crew",
                    occurredAt: .now.addingTimeInterval(-129_600)
                ),
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE000005-0000-4000-8000-000000000005")!,
                    posterId: stageBackdropId,
                    kind: .statusChanged,
                    message: "Status changed from Draft to In Review.",
                    actorName: "Dev P.",
                    occurredAt: .now.addingTimeInterval(-21_600)
                ),
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE000006-0000-4000-8000-000000000006")!,
                    posterId: stageBackdropId,
                    kind: .commentAdded,
                    message: "Comment added on v1.",
                    actorName: "Stage Crew",
                    occurredAt: .now.addingTimeInterval(-18_000)
                ),
            ],
            menuBoardId: [
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE000007-0000-4000-8000-000000000007")!,
                    posterId: menuBoardId,
                    kind: .created,
                    message: "Poster requested for Food Court A.",
                    actorName: "Vendor Team A",
                    occurredAt: .now.addingTimeInterval(-115_200)
                ),
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE000008-0000-4000-8000-000000000008")!,
                    posterId: menuBoardId,
                    kind: .statusChanged,
                    message: "Status changed from In Review to Rejected. Reason: Prices for stall 3 are outdated — please pull the latest sheet.",
                    actorName: "Design Lead",
                    occurredAt: .now.addingTimeInterval(-14_400)
                ),
            ],
            loungeSignageId: [
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE000009-0000-4000-8000-000000000009")!,
                    posterId: loungeSignageId,
                    kind: .created,
                    message: "Poster requested for Platinum Lounge.",
                    actorName: "Host Team",
                    occurredAt: .now.addingTimeInterval(-28_800)
                ),
            ],
            workshopStandeeId: [
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE00000A-0000-4000-8000-00000000000A")!,
                    posterId: workshopStandeeId,
                    kind: .created,
                    message: "Poster requested for Main Auditorium.",
                    actorName: "Ops Desk",
                    occurredAt: .now.addingTimeInterval(-172_800)
                ),
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE00000B-0000-4000-8000-00000000000B")!,
                    posterId: workshopStandeeId,
                    kind: .versionUploaded,
                    message: "v2 uploaded with room numbers.",
                    actorName: "Anita R.",
                    occurredAt: .now.addingTimeInterval(-10_800)
                ),
            ],
            closingSocialId: [
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE00000C-0000-4000-8000-00000000000C")!,
                    posterId: closingSocialId,
                    kind: .created,
                    message: "Poster requested for Main Auditorium.",
                    actorName: "Comms Team A",
                    occurredAt: .now.addingTimeInterval(-201_600)
                ),
                PosterTimelineEntry(
                    id: UUID(uuidString: "FE00000D-0000-4000-8000-00000000000D")!,
                    posterId: closingSocialId,
                    kind: .statusChanged,
                    message: "Status changed from Draft to Cancelled.",
                    actorName: "Comms Team A",
                    occurredAt: .now.addingTimeInterval(-172_800)
                ),
            ],
        ]
    }
}
