//
//  EventEntriesViewModel.swift
//  convene
//
//  Drives the event entry (gate check-in) screen: entry list, registered
//  attendee roster, and add/update/remove mutations.
//

import Foundation
import Observation

@Observable
@MainActor
final class EventEntriesViewModel {
    let eventId: UUID

    var entries: [EventEntry] = []
    var roster: [RegisteredAttendee] = []
    var isLoading = false
    var isPerformingAction = false
    var errorMessage: String?
    var hasLoadedOnce = false

    var searchText = ""
    var kindFilter: EventEntryKind?

    init(eventId: UUID) {
        self.eventId = eventId
    }

    var filteredEntries: [EventEntry] {
        entries.filter { entry in
            if let kindFilter, entry.kind != kindFilter { return false }

            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return true }
            return entry.attendeeName.localizedCaseInsensitiveContains(query)
                || (entry.organization?.localizedCaseInsensitiveContains(query) ?? false)
                || (entry.email?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    var registeredCount: Int {
        entries.filter { $0.kind == .registered }.count
    }

    var walkInCount: Int {
        entries.filter { $0.kind == .adHoc }.count
    }

    /// Registered attendees who have not been checked in yet.
    var availableAttendees: [RegisteredAttendee] {
        let enteredIds = Set(entries.compactMap(\.registeredAttendeeId))
        return roster.filter { !enteredIds.contains($0.id) }
    }

    func load(using service: EventService) async {
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            hasLoadedOnce = true
        }

        async let entriesTask = service.fetchEntries(eventId: eventId)
        async let rosterTask = service.fetchRegisteredAttendees(eventId: eventId)

        do {
            let (loadedEntries, loadedRoster) = try await (entriesTask, rosterTask)
            entries = loadedEntries
            roster = loadedRoster
        } catch {
            errorMessage = "Couldn't load entries. Pull to refresh and try again."
        }
    }

    /// Returns true on success so the sheet can dismiss.
    func addAdHoc(draft: EventEntryDraft, enteredBy: String, using service: EventService) async -> Bool {
        await perform {
            try await service.addAdHocEntry(eventId: self.eventId, draft: draft, enteredBy: enteredBy)
        } reload: { service }
    }

    func addRegistered(
        attendeeIds: [UUID],
        gateNote: String?,
        enteredBy: String,
        using service: EventService
    ) async -> Bool {
        await perform {
            try await service.addRegisteredEntries(
                eventId: self.eventId,
                attendeeIds: attendeeIds,
                gateNote: gateNote,
                enteredBy: enteredBy
            )
        } reload: { service }
    }

    func update(entryId: UUID, draft: EventEntryDraft, using service: EventService) async -> Bool {
        await perform {
            try await service.updateEntry(id: entryId, eventId: self.eventId, draft: draft)
        } reload: { service }
    }

    func remove(entry: EventEntry, using service: EventService) async {
        _ = await perform {
            try await service.removeEntry(id: entry.id, eventId: self.eventId)
        } reload: { service }
    }

    private func perform(
        _ action: () async throws -> some Any,
        reload service: () -> EventService
    ) async -> Bool {
        isPerformingAction = true
        errorMessage = nil
        defer { isPerformingAction = false }

        do {
            _ = try await action()
            entries = try await service().fetchEntries(eventId: eventId)
            return true
        } catch {
            errorMessage = (error as? EventServiceError)?.errorDescription
                ?? "That action couldn't be completed. Try again."
            return false
        }
    }
}
