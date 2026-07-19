//
//  PosterStatus.swift
//  convene
//
//  Review workflow for posters — evolves `DesignAsset.isApproved` into a
//  full lifecycle with explicit allowed transitions.
//

import SwiftUI

enum PosterStatus: String, Codable, CaseIterable, Identifiable, Hashable {
    case draft = "DRAFT"
    case inReview = "IN_REVIEW"
    case approved = "APPROVED"
    case rejected = "REJECTED"
    case cancelled = "CANCELLED"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .draft: "Draft"
        case .inReview: "In Review"
        case .approved: "Approved"
        case .rejected: "Rejected"
        case .cancelled: "Cancelled"
        }
    }

    var systemImage: String {
        switch self {
        case .draft: "pencil.circle.fill"
        case .inReview: "clock.badge.questionmark.fill"
        case .approved: "checkmark.seal.fill"
        case .rejected: "xmark.seal.fill"
        case .cancelled: "slash.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .draft: Color.conveneTextSecondary
        case .inReview: .googleYellow
        case .approved: .googleGreen
        case .rejected: .googleRed
        case .cancelled: Color.conveneTextTertiary
        }
    }

    /// Statuses this one may move to. Drives which actions the UI offers
    /// and which transitions the service accepts.
    var allowedTransitions: Set<PosterStatus> {
        switch self {
        case .draft: [.inReview, .cancelled]
        case .inReview: [.approved, .rejected, .cancelled]
        case .rejected: [.inReview, .cancelled]
        case .approved, .cancelled: []
        }
    }

    func canTransition(to next: PosterStatus) -> Bool {
        allowedTransitions.contains(next)
    }

    /// Terminal states allow no further review actions or edits.
    var isTerminal: Bool { allowedTransitions.isEmpty }
}
