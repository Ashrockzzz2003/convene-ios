//
//  PosterService.swift
//  convene
//
//  Poster domain service — protocol for the Posters tab plus a mock
//  implementation backed by a single MainActor-isolated mutable store
//  so list/detail/forms all observe the same data.
//

import Foundation

// MARK: - Errors

enum PosterServiceError: LocalizedError, Equatable {
    case posterNotFound
    case venueNotFound
    case emptyTitle
    case emptyComment
    case invalidTransition(from: PosterStatus, to: PosterStatus)

    var errorDescription: String? {
        switch self {
        case .posterNotFound:
            "This poster could not be found."
        case .venueNotFound:
            "The selected venue could not be found."
        case .emptyTitle:
            "A poster needs a title before it can be saved."
        case .emptyComment:
            "Comments cannot be empty."
        case .invalidTransition(let from, let to):
            "A poster that is \(from.displayName.lowercased()) cannot move to \(to.displayName.lowercased())."
        }
    }
}

// MARK: - Protocol

protocol PosterService: Sendable {
    func fetchPosters() async throws -> [Poster]
    func fetchPoster(id: UUID) async throws -> Poster
    func fetchVenueRefs() async throws -> [PosterVenueRef]
    func fetchEventRefs(venueId: UUID) async throws -> [PosterEventRef]

    @discardableResult
    func createPoster(_ draft: PosterDraft, requestedBy: String) async throws -> Poster
    @discardableResult
    func updatePoster(id: UUID, draft: PosterDraft, editorName: String) async throws -> Poster

    @discardableResult
    func submitForReview(id: UUID, actorName: String) async throws -> Poster
    @discardableResult
    func approvePoster(id: UUID, reviewerName: String) async throws -> Poster
    @discardableResult
    func rejectPoster(id: UUID, reason: String, reviewerName: String) async throws -> Poster
    @discardableResult
    func cancelPoster(id: UUID, actorName: String) async throws -> Poster

    func fetchComments(posterId: UUID) async throws -> [PosterComment]
    @discardableResult
    func addComment(posterId: UUID, message: String, authorName: String) async throws -> PosterComment
    func fetchTimeline(posterId: UUID) async throws -> [PosterTimelineEntry]
}

// MARK: - Mock implementation

struct MockPosterService: PosterService {
    private var store: MockPosterStore { .shared }

    func fetchPosters() async throws -> [Poster] {
        try await Task.sleep(for: .milliseconds(500))
        return store.allPosters()
    }

    func fetchPoster(id: UUID) async throws -> Poster {
        try await Task.sleep(for: .milliseconds(300))
        guard let poster = store.poster(id: id) else {
            throw PosterServiceError.posterNotFound
        }
        return poster
    }

    func fetchVenueRefs() async throws -> [PosterVenueRef] {
        try await Task.sleep(for: .milliseconds(200))
        return store.venueRefs
    }

    func fetchEventRefs(venueId: UUID) async throws -> [PosterEventRef] {
        try await Task.sleep(for: .milliseconds(200))
        return store.eventRefs.filter { $0.venueId == venueId }
    }

    @discardableResult
    func createPoster(_ draft: PosterDraft, requestedBy: String) async throws -> Poster {
        try await Task.sleep(for: .milliseconds(500))
        return try store.create(draft, requestedBy: requestedBy)
    }

    @discardableResult
    func updatePoster(id: UUID, draft: PosterDraft, editorName: String) async throws -> Poster {
        try await Task.sleep(for: .milliseconds(400))
        return try store.update(id: id, draft: draft, editorName: editorName)
    }

    @discardableResult
    func submitForReview(id: UUID, actorName: String) async throws -> Poster {
        try await Task.sleep(for: .milliseconds(300))
        return try store.transition(id: id, to: .inReview, actorName: actorName, note: nil)
    }

    @discardableResult
    func approvePoster(id: UUID, reviewerName: String) async throws -> Poster {
        try await Task.sleep(for: .milliseconds(300))
        return try store.transition(id: id, to: .approved, actorName: reviewerName, note: nil)
    }

    @discardableResult
    func rejectPoster(id: UUID, reason: String, reviewerName: String) async throws -> Poster {
        try await Task.sleep(for: .milliseconds(300))
        return try store.transition(id: id, to: .rejected, actorName: reviewerName, note: reason)
    }

    @discardableResult
    func cancelPoster(id: UUID, actorName: String) async throws -> Poster {
        try await Task.sleep(for: .milliseconds(300))
        return try store.transition(id: id, to: .cancelled, actorName: actorName, note: nil)
    }

    func fetchComments(posterId: UUID) async throws -> [PosterComment] {
        try await Task.sleep(for: .milliseconds(250))
        return store.comments(posterId: posterId)
    }

    @discardableResult
    func addComment(posterId: UUID, message: String, authorName: String) async throws -> PosterComment {
        try await Task.sleep(for: .milliseconds(300))
        return try store.addComment(posterId: posterId, message: message, authorName: authorName)
    }

    func fetchTimeline(posterId: UUID) async throws -> [PosterTimelineEntry] {
        try await Task.sleep(for: .milliseconds(250))
        return store.timeline(posterId: posterId)
    }
}

// MARK: - Mutable store

/// Single source of truth behind `MockPosterService`. MainActor-isolated
/// (the project default), so concurrent mutation is data-race safe.
final class MockPosterStore {
    static let shared = MockPosterStore()

    private var posters: [Poster]
    private var commentsByPoster: [UUID: [PosterComment]]
    private var timelineByPoster: [UUID: [PosterTimelineEntry]]

    let venueRefs: [PosterVenueRef]
    let eventRefs: [PosterEventRef]

    private init() {
        venueRefs = MockPosterSeed.venueRefs
        eventRefs = MockPosterSeed.eventRefs
        posters = MockPosterSeed.posters
        commentsByPoster = MockPosterSeed.commentsByPoster
        timelineByPoster = MockPosterSeed.timelineByPoster
    }

    func allPosters() -> [Poster] {
        posters.sorted { $0.updatedAt > $1.updatedAt }
    }

    func poster(id: UUID) -> Poster? {
        posters.first { $0.id == id }
    }

    func comments(posterId: UUID) -> [PosterComment] {
        (commentsByPoster[posterId] ?? []).sorted { $0.createdAt > $1.createdAt }
    }

    func timeline(posterId: UUID) -> [PosterTimelineEntry] {
        (timelineByPoster[posterId] ?? []).sorted { $0.occurredAt > $1.occurredAt }
    }

    func create(_ draft: PosterDraft, requestedBy: String) throws -> Poster {
        guard draft.isValid else { throw PosterServiceError.emptyTitle }
        guard let venue = venueRefs.first(where: { $0.id == draft.venueId }) else {
            throw PosterServiceError.venueNotFound
        }
        let event = draft.eventId.flatMap { eventId in
            eventRefs.first { $0.id == eventId && $0.venueId == venue.id }
        }

        let poster = Poster(
            title: draft.trimmedTitle,
            details: draft.details?.nilIfBlank,
            posterType: draft.posterType,
            status: .draft,
            venue: venue,
            event: event,
            currentVersion: 1,
            attachments: [],
            requestedBy: requestedBy,
            assignedDesigner: draft.assignedDesigner?.nilIfBlank,
            dueDate: draft.dueDate
        )
        posters.append(poster)
        appendTimeline(
            posterId: poster.id,
            kind: .created,
            message: "Poster requested for \(venue.name).",
            actorName: requestedBy
        )
        return poster
    }

    func update(id: UUID, draft: PosterDraft, editorName: String) throws -> Poster {
        guard draft.isValid else { throw PosterServiceError.emptyTitle }
        guard let index = posters.firstIndex(where: { $0.id == id }) else {
            throw PosterServiceError.posterNotFound
        }
        guard let venue = venueRefs.first(where: { $0.id == draft.venueId }) else {
            throw PosterServiceError.venueNotFound
        }
        let event = draft.eventId.flatMap { eventId in
            eventRefs.first { $0.id == eventId && $0.venueId == venue.id }
        }

        let existing = posters[index]
        let updated = Poster(
            id: existing.id,
            title: draft.trimmedTitle,
            details: draft.details?.nilIfBlank,
            posterType: draft.posterType,
            status: existing.status,
            venue: venue,
            event: event,
            currentVersion: existing.currentVersion,
            attachments: existing.attachments,
            requestedBy: existing.requestedBy,
            assignedDesigner: draft.assignedDesigner?.nilIfBlank,
            dueDate: draft.dueDate,
            rejectionReason: existing.rejectionReason,
            createdAt: existing.createdAt,
            updatedAt: .now
        )
        posters[index] = updated
        appendTimeline(
            posterId: id,
            kind: .edited,
            message: "Poster details updated.",
            actorName: editorName
        )
        return updated
    }

    func transition(id: UUID, to next: PosterStatus, actorName: String, note: String?) throws -> Poster {
        guard let index = posters.firstIndex(where: { $0.id == id }) else {
            throw PosterServiceError.posterNotFound
        }
        let existing = posters[index]
        guard existing.status.canTransition(to: next) else {
            throw PosterServiceError.invalidTransition(from: existing.status, to: next)
        }

        let updated = Poster(
            id: existing.id,
            title: existing.title,
            details: existing.details,
            posterType: existing.posterType,
            status: next,
            venue: existing.venue,
            event: existing.event,
            currentVersion: existing.currentVersion,
            attachments: existing.attachments,
            requestedBy: existing.requestedBy,
            assignedDesigner: existing.assignedDesigner,
            dueDate: existing.dueDate,
            rejectionReason: next == .rejected ? note?.nilIfBlank : nil,
            createdAt: existing.createdAt,
            updatedAt: .now
        )
        posters[index] = updated

        var message = "Status changed from \(existing.status.displayName) to \(next.displayName)."
        if next == .rejected, let note = note?.nilIfBlank {
            message += " Reason: \(note)"
        }
        appendTimeline(posterId: id, kind: .statusChanged, message: message, actorName: actorName)
        return updated
    }

    func addComment(posterId: UUID, message: String, authorName: String) throws -> PosterComment {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw PosterServiceError.emptyComment }
        guard let poster = poster(id: posterId) else {
            throw PosterServiceError.posterNotFound
        }

        let comment = PosterComment(
            posterId: posterId,
            version: poster.currentVersion,
            authorName: authorName,
            message: trimmed
        )
        commentsByPoster[posterId, default: []].append(comment)
        appendTimeline(
            posterId: posterId,
            kind: .commentAdded,
            message: "Comment added on v\(poster.currentVersion).",
            actorName: authorName
        )
        return comment
    }

    private func appendTimeline(
        posterId: UUID,
        kind: PosterTimelineEventKind,
        message: String,
        actorName: String
    ) {
        let entry = PosterTimelineEntry(
            posterId: posterId,
            kind: kind,
            message: message,
            actorName: actorName
        )
        timelineByPoster[posterId, default: []].append(entry)
    }
}

private extension String {
    var nilIfBlank: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
