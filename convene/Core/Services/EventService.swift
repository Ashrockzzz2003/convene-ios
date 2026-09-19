//
//  EventService.swift
//  convene
//

import Foundation

struct EventDetailPayload: Equatable {
    let event: VenueEvent
    let venue: Venue
}

protocol EventService: Sendable {
    func fetchSampleEvents(limit: Int) async throws -> [HubEventItem]
    func fetchEvents() async throws -> [HubEventItem]
    func fetchEventDetail(id: UUID) async throws -> EventDetailPayload
    func fetchEventStatusUpdates(id: UUID) async throws -> [StatusUpdateEntry]

    // Entries (`/event/:id/entry`)
    func fetchEntries(eventId: UUID) async throws -> [EventEntry]
    func fetchRegisteredAttendees(eventId: UUID) async throws -> [RegisteredAttendee]
    @discardableResult
    func addAdHocEntry(eventId: UUID, draft: EventEntryDraft, enteredBy: String) async throws -> EventEntry
    @discardableResult
    func addRegisteredEntries(
        eventId: UUID,
        attendeeIds: [UUID],
        gateNote: String?,
        enteredBy: String
    ) async throws -> [EventEntry]
    @discardableResult
    func updateEntry(id: UUID, eventId: UUID, draft: EventEntryDraft) async throws -> EventEntry
    func removeEntry(id: UUID, eventId: UUID) async throws
}

enum EventServiceError: LocalizedError {
    case eventNotFound
    case entryNotFound
    case attendeeNotFound
    case emptyAttendeeName
    case alreadyEntered(name: String)

    var errorDescription: String? {
        switch self {
        case .eventNotFound:
            "This event could not be found."
        case .entryNotFound:
            "This entry could not be found."
        case .attendeeNotFound:
            "That registered attendee could not be found."
        case .emptyAttendeeName:
            "An entry needs the attendee's name."
        case .alreadyEntered(let name):
            "\(name) has already been checked in."
        }
    }
}

struct MockEventService: EventService {
    func fetchSampleEvents(limit: Int = 5) async throws -> [HubEventItem] {
        try await Task.sleep(for: .milliseconds(220))
        return Array(MockVenueCatalog.allEvents().prefix(limit))
    }

    func fetchEvents() async throws -> [HubEventItem] {
        try await Task.sleep(for: .milliseconds(320))
        return MockVenueCatalog.allEvents()
    }

    func fetchEventDetail(id: UUID) async throws -> EventDetailPayload {
        try await Task.sleep(for: .milliseconds(280))
        guard let item = MockVenueCatalog.allEvents().first(where: { $0.event.id == id }),
              let venue = MockVenueCatalog.detail(for: item.event.venueId)?.venue else {
            throw EventServiceError.eventNotFound
        }
        return EventDetailPayload(
            event: item.event,
            venue: venue
        )
    }

    func fetchEventStatusUpdates(id: UUID) async throws -> [StatusUpdateEntry] {
        let payload = try await fetchEventDetail(id: id)
        return MockHubOperations.eventTimeline(for: payload.event).map { status in
            StatusUpdateEntry(
                id: status.id,
                target: .event(id),
                message: status.message,
                category: .info,
                source: status.source == .ai ? .aiGenerated : .manual,
                authorName: status.source == .manual ? "Event team" : nil,
                createdAt: status.createdAt,
                updatedAt: status.createdAt
            )
        }
    }

    // MARK: - Entries

    private var entryStore: MockEventEntryStore { .shared }

    func fetchEntries(eventId: UUID) async throws -> [EventEntry] {
        try await Task.sleep(for: .milliseconds(300))
        return entryStore.entries(eventId: eventId)
    }

    func fetchRegisteredAttendees(eventId: UUID) async throws -> [RegisteredAttendee] {
        try await Task.sleep(for: .milliseconds(250))
        return entryStore.registeredAttendees(eventId: eventId)
    }

    @discardableResult
    func addAdHocEntry(eventId: UUID, draft: EventEntryDraft, enteredBy: String) async throws -> EventEntry {
        try await Task.sleep(for: .milliseconds(350))
        return try entryStore.addAdHoc(eventId: eventId, draft: draft, enteredBy: enteredBy)
    }

    @discardableResult
    func addRegisteredEntries(
        eventId: UUID,
        attendeeIds: [UUID],
        gateNote: String?,
        enteredBy: String
    ) async throws -> [EventEntry] {
        try await Task.sleep(for: .milliseconds(350))
        return try entryStore.addRegistered(
            eventId: eventId,
            attendeeIds: attendeeIds,
            gateNote: gateNote,
            enteredBy: enteredBy
        )
    }

    @discardableResult
    func updateEntry(id: UUID, eventId: UUID, draft: EventEntryDraft) async throws -> EventEntry {
        try await Task.sleep(for: .milliseconds(300))
        return try entryStore.update(id: id, eventId: eventId, draft: draft)
    }

    func removeEntry(id: UUID, eventId: UUID) async throws {
        try await Task.sleep(for: .milliseconds(250))
        try entryStore.remove(id: id, eventId: eventId)
    }
}

// MARK: - Entry store

/// Single source of truth for event entries and registration rosters behind
/// `MockEventService`. MainActor-isolated (the project default), so list,
/// detail, and sheets all observe the same data safely.
final class MockEventEntryStore {
    static let shared = MockEventEntryStore()

    private var entriesByEvent: [UUID: [EventEntry]] = [:]
    private var rosterByEvent: [UUID: [RegisteredAttendee]] = [:]

    private static let namePool: [(name: String, organization: String?)] = [
        ("Aarav Menon", "Amrita University"),
        ("Diya Krishnan", "Amrita University"),
        ("Rahul Iyer", "TechNova Labs"),
        ("Sneha Pillai", "TechNova Labs"),
        ("Vikram Shetty", "Zenith Media"),
        ("Ananya Rao", nil),
        ("Karthik Subramanian", "CloudWorks"),
        ("Meera Nair", "CloudWorks"),
        ("Arjun Das", "Press Corps"),
        ("Lakshmi Venkatesh", nil),
        ("Rohan Kulkarni", "Skyline Events"),
        ("Priya Raghavan", "Amrita University"),
    ]

    private init() {
        seed()
    }

    func entries(eventId: UUID) -> [EventEntry] {
        (entriesByEvent[eventId] ?? []).sorted { $0.enteredAt > $1.enteredAt }
    }

    func registeredAttendees(eventId: UUID) -> [RegisteredAttendee] {
        if let roster = rosterByEvent[eventId] {
            return roster
        }
        let roster = Self.makeRoster(eventId: eventId)
        rosterByEvent[eventId] = roster
        return roster
    }

    /// Synchronous snapshot for SwiftUI previews (store already seeded at init).
    func previewSnapshot(eventId: UUID) -> (entries: [EventEntry], roster: [RegisteredAttendee]) {
        (entries(eventId: eventId), registeredAttendees(eventId: eventId))
    }

    func addAdHoc(eventId: UUID, draft: EventEntryDraft, enteredBy: String) throws -> EventEntry {
        guard draft.isValid else { throw EventServiceError.emptyAttendeeName }

        let entry = EventEntry(
            eventId: eventId,
            kind: .adHoc,
            attendeeName: draft.trimmedName,
            email: draft.email.nilIfBlank,
            organization: draft.organization.nilIfBlank,
            gateNote: draft.gateNote.nilIfBlank,
            enteredBy: enteredBy
        )
        entriesByEvent[eventId, default: []].append(entry)
        return entry
    }

    func addRegistered(
        eventId: UUID,
        attendeeIds: [UUID],
        gateNote: String?,
        enteredBy: String
    ) throws -> [EventEntry] {
        let roster = registeredAttendees(eventId: eventId)
        let existing = entriesByEvent[eventId] ?? []

        var added: [EventEntry] = []
        for attendeeId in attendeeIds {
            guard let attendee = roster.first(where: { $0.id == attendeeId }) else {
                throw EventServiceError.attendeeNotFound
            }
            if existing.contains(where: { $0.registeredAttendeeId == attendeeId })
                || added.contains(where: { $0.registeredAttendeeId == attendeeId }) {
                throw EventServiceError.alreadyEntered(name: attendee.name)
            }
            added.append(
                EventEntry(
                    eventId: eventId,
                    kind: .registered,
                    registeredAttendeeId: attendee.id,
                    attendeeName: attendee.name,
                    email: attendee.email,
                    organization: attendee.organization,
                    gateNote: gateNote?.nilIfBlank,
                    enteredBy: enteredBy
                )
            )
        }
        entriesByEvent[eventId, default: []].append(contentsOf: added)
        return added
    }

    func update(id: UUID, eventId: UUID, draft: EventEntryDraft) throws -> EventEntry {
        guard draft.isValid else { throw EventServiceError.emptyAttendeeName }
        guard var eventEntries = entriesByEvent[eventId],
              let index = eventEntries.firstIndex(where: { $0.id == id }) else {
            throw EventServiceError.entryNotFound
        }

        var entry = eventEntries[index]
        // Registered names stay pinned to the roster; walk-ins are editable.
        if entry.kind == .adHoc {
            entry.attendeeName = draft.trimmedName
        }
        entry.email = draft.email.nilIfBlank
        entry.organization = draft.organization.nilIfBlank
        entry.gateNote = draft.gateNote.nilIfBlank
        entry.updatedAt = .now
        eventEntries[index] = entry
        entriesByEvent[eventId] = eventEntries
        return entry
    }

    func remove(id: UUID, eventId: UUID) throws {
        guard var eventEntries = entriesByEvent[eventId],
              let index = eventEntries.firstIndex(where: { $0.id == id }) else {
            throw EventServiceError.entryNotFound
        }
        eventEntries.remove(at: index)
        entriesByEvent[eventId] = eventEntries
    }

    // MARK: - Seeding

    /// Deterministic roster: pick 8 people from the pool, offset by a hash of
    /// the event id so different events see different (but stable) rosters.
    private static func makeRoster(eventId: UUID) -> [RegisteredAttendee] {
        let offset = abs(eventId.hashValue) % namePool.count
        return (0..<8).map { slot in
            let person = namePool[(offset + slot) % namePool.count]
            return RegisteredAttendee(
                eventId: eventId,
                name: person.name,
                email: Self.email(for: person.name),
                organization: person.organization
            )
        }
    }

    private static func email(for name: String) -> String {
        let local = name.lowercased()
            .replacingOccurrences(of: " ", with: ".")
        return "\(local)@example.com"
    }

    /// Pre-populate the first seeded event (Opening Keynote) so the screen
    /// isn't empty on first launch.
    private func seed() {
        guard let keynoteId = UUID(uuidString: "E1000001-0000-4000-8000-000000000001") else { return }
        let roster = registeredAttendees(eventId: keynoteId)
        guard roster.count >= 2 else { return }

        entriesByEvent[keynoteId] = [
            EventEntry(
                id: UUID(uuidString: "EE000001-0000-4000-8000-000000000001")!,
                eventId: keynoteId,
                kind: .registered,
                registeredAttendeeId: roster[0].id,
                attendeeName: roster[0].name,
                email: roster[0].email,
                organization: roster[0].organization,
                enteredBy: "Gate desk",
                enteredAt: .now.addingTimeInterval(-2_400),
                updatedAt: .now.addingTimeInterval(-2_400)
            ),
            EventEntry(
                id: UUID(uuidString: "EE000002-0000-4000-8000-000000000002")!,
                eventId: keynoteId,
                kind: .registered,
                registeredAttendeeId: roster[1].id,
                attendeeName: roster[1].name,
                email: roster[1].email,
                organization: roster[1].organization,
                gateNote: "Front-row reserved seat",
                enteredBy: "Gate desk",
                enteredAt: .now.addingTimeInterval(-1_500),
                updatedAt: .now.addingTimeInterval(-1_500)
            ),
            EventEntry(
                id: UUID(uuidString: "EE000003-0000-4000-8000-000000000003")!,
                eventId: keynoteId,
                kind: .adHoc,
                attendeeName: "Sanjay Gupta",
                organization: "City Press",
                gateNote: "Walk-in press pass",
                enteredBy: "Gate desk",
                enteredAt: .now.addingTimeInterval(-600),
                updatedAt: .now.addingTimeInterval(-600)
            ),
        ]
    }
}

private extension String {
    var nilIfBlank: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
