//
//  PosterDraft.swift
//  convene
//
//  Editable payload used by the create/edit form and accepted by
//  `PosterService.createPoster`/`updatePoster`.
//

import Foundation

struct PosterDraft: Equatable, Hashable, Codable {
    var title: String
    var details: String?
    var posterType: PosterType
    var venueId: UUID
    var eventId: UUID?
    var assignedDesigner: String?
    var dueDate: Date?

    init(
        title: String = "",
        details: String? = nil,
        posterType: PosterType = .banner,
        venueId: UUID,
        eventId: UUID? = nil,
        assignedDesigner: String? = nil,
        dueDate: Date? = nil
    ) {
        self.title = title
        self.details = details
        self.posterType = posterType
        self.venueId = venueId
        self.eventId = eventId
        self.assignedDesigner = assignedDesigner
        self.dueDate = dueDate
    }

    init(from poster: Poster) {
        self.init(
            title: poster.title,
            details: poster.details,
            posterType: poster.posterType,
            venueId: poster.venue.id,
            eventId: poster.event?.id,
            assignedDesigner: poster.assignedDesigner,
            dueDate: poster.dueDate
        )
    }

    var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isValid: Bool {
        !trimmedTitle.isEmpty
    }
}
