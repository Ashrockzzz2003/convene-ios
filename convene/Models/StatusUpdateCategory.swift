//
//  StatusUpdateCategory.swift
//  convene
//
//  Extra categories for status updates (verticals are also valid categories).
//

import SwiftUI

nonisolated enum StatusUpdateCategory: String, Codable, CaseIterable, Sendable {
    case info = "INFO"
    case warning = "WARNING"
    case blocker = "BLOCKER"
    case general = "GENERAL"

    var displayName: String {
        switch self {
        case .info: "Info"
        case .warning: "Warning"
        case .blocker: "Blocker"
        case .general: "General"
        }
    }

    var tint: Color {
        switch self {
        case .info: Color.conveneAccent
        case .warning: Color.googleYellow
        case .blocker: Color.googleRed
        case .general: Color.conveneTextSecondary
        }
    }

    var systemImage: String {
        switch self {
        case .info: "info.circle.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .blocker: "octagon.fill"
        case .general: "text.bubble.fill"
        }
    }
}

nonisolated enum StaffAllotmentStatus: String, Codable, CaseIterable, Sendable {
    case upcoming = "UPCOMING"
    case ongoing = "ONGOING"
    case completed = "COMPLETED"
    case atRisk = "AT_RISK"
    case danger = "DANGER"

    var displayName: String {
        switch self {
        case .upcoming: "Upcoming"
        case .ongoing: "Ongoing"
        case .completed: "Completed"
        case .atRisk: "At Risk"
        case .danger: "Danger"
        }
    }

    var tint: Color {
        switch self {
        case .upcoming: Color.conveneTextSecondary
        case .ongoing: Color.googleGreen
        case .completed: Color.googleGreen
        case .atRisk: Color.googleYellow
        case .danger: Color.googleRed
        }
    }
}
