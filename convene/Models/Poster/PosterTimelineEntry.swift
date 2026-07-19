//
//  PosterTimelineEntry.swift
//  convene
//
//  Audit-style activity trail for a poster: creation, edits, version
//  uploads, status changes, and comments.
//

import SwiftUI

enum PosterTimelineEventKind: String, Codable, CaseIterable, Identifiable, Hashable {
    case created = "CREATED"
    case edited = "EDITED"
    case versionUploaded = "VERSION_UPLOADED"
    case statusChanged = "STATUS_CHANGED"
    case commentAdded = "COMMENT_ADDED"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .created: "sparkles"
        case .edited: "pencil"
        case .versionUploaded: "square.and.arrow.up"
        case .statusChanged: "arrow.triangle.2.circlepath"
        case .commentAdded: "text.bubble"
        }
    }

    var tint: Color {
        switch self {
        case .created: .googleBlue
        case .edited: Color.conveneTextSecondary
        case .versionUploaded: .googleGreen
        case .statusChanged: .googleYellow
        case .commentAdded: Color.conveneAccent
        }
    }
}

struct PosterTimelineEntry: Identifiable, Equatable, Hashable, Codable {
    let id: UUID
    let posterId: UUID
    let kind: PosterTimelineEventKind
    let message: String
    let actorName: String
    let occurredAt: Date

    init(
        id: UUID = UUID(),
        posterId: UUID,
        kind: PosterTimelineEventKind,
        message: String,
        actorName: String,
        occurredAt: Date = .now
    ) {
        self.id = id
        self.posterId = posterId
        self.kind = kind
        self.message = message
        self.actorName = actorName
        self.occurredAt = occurredAt
    }
}
