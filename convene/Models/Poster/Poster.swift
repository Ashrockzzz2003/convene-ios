//
//  Poster.swift
//  convene
//
//  Rich poster model — evolves the minimal `DesignAsset` (title + type
//  string + isApproved flag) into a full workflow entity with venue/event
//  associations, versioned attachments, and review status.
//

import Foundation

struct Poster: Identifiable, Equatable, Hashable, Codable {
    let id: UUID
    let title: String
    let details: String?
    let posterType: PosterType
    let status: PosterStatus
    let venue: PosterVenueRef
    /// Optional event association — a poster can be venue-wide.
    let event: PosterEventRef?
    /// Latest version number (1-based). Attachments reference versions.
    let currentVersion: Int
    let attachments: [PosterAttachment]
    let requestedBy: String
    let assignedDesigner: String?
    let dueDate: Date?
    /// Populated when the poster was rejected, explaining why.
    let rejectionReason: String?
    let createdAt: Date
    let updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        details: String? = nil,
        posterType: PosterType = .banner,
        status: PosterStatus = .draft,
        venue: PosterVenueRef,
        event: PosterEventRef? = nil,
        currentVersion: Int = 1,
        attachments: [PosterAttachment] = [],
        requestedBy: String,
        assignedDesigner: String? = nil,
        dueDate: Date? = nil,
        rejectionReason: String? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.details = details
        self.posterType = posterType
        self.status = status
        self.venue = venue
        self.event = event
        self.currentVersion = currentVersion
        self.attachments = attachments
        self.requestedBy = requestedBy
        self.assignedDesigner = assignedDesigner
        self.dueDate = dueDate
        self.rejectionReason = rejectionReason
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// Attachments for the latest version, newest first.
    var currentAttachments: [PosterAttachment] {
        attachments
            .filter { $0.version == currentVersion }
            .sorted { $0.uploadedAt > $1.uploadedAt }
    }

    var isOverdue: Bool {
        guard let dueDate, !status.isTerminal else { return false }
        return dueDate < .now
    }

    /// One-line summary for list rows: "Main Auditorium · Opening Keynote".
    var associationSummary: String {
        if let event {
            "\(venue.name) · \(event.name)"
        } else {
            venue.name
        }
    }
}
