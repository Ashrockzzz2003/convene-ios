//
//  TransportConstants.swift
//  convene
//
//  Mirrors backend TRANSPORT_* constants.
//

import Foundation
import SwiftUI

/// Mirrors backend TRANSPORT_REQUEST_STATUS — lifecycle of a cab request.
nonisolated enum TransportRequestStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case new = "NEW"
    case allotted = "ALLOTTED"
    case done = "DONE"
    case cancelled = "CANCELLED"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .new: "New"
        case .allotted: "Allotted"
        case .done: "Done"
        case .cancelled: "Cancelled"
        }
    }

    var systemImage: String {
        switch self {
        case .new: "tray.and.arrow.down.fill"
        case .allotted: "car.fill"
        case .done: "checkmark.circle.fill"
        case .cancelled: "xmark.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .new: .googleYellow
        case .allotted: .conveneAccent
        case .done: .googleGreen
        case .cancelled: .googleRed
        }
    }

    /// Statuses that still accept fleet assignment / cancellation.
    var isActive: Bool {
        self == .new || self == .allotted
    }
}

/// Mirrors backend NOTIFY_AUDIENCE for transport notifications.
nonisolated enum TransportNotifyAudience: String, Codable, CaseIterable, Identifiable, Sendable {
    case endUser = "END_USER"
    case involved = "INVOLVED"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .endUser: "End user"
        case .involved: "Involved staff"
        }
    }

    var systemImage: String {
        switch self {
        case .endUser: "person.fill"
        case .involved: "person.3.fill"
        }
    }
}

nonisolated enum TransportPickupLocation: String, Codable, CaseIterable, Identifiable, Sendable {
    case airport = "AIRPORT"
    case railwayStation = "RAILWAY_STATION"
    case googleMapsURL = "GOOGLE_MAPS_URL"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .airport: "Airport"
        case .railwayStation: "Railway station"
        case .googleMapsURL: "Google Maps link / pin"
        }
    }

    var systemImage: String {
        switch self {
        case .airport: "airplane.arrival"
        case .railwayStation: "tram.fill"
        case .googleMapsURL: "mappin.and.ellipse"
        }
    }
}

nonisolated enum TransportCarType: String, Codable, CaseIterable, Identifiable, Sendable {
    case amrita = "AMRITA"
    case redTaxi = "RED_TAXI"
    case other = "OTHER"

    var id: String { rawValue }

    var displayName: String {
        rawValue.replacingOccurrences(of: "_", with: " ")
    }
}

nonisolated enum SelfServeCabRequestKind {
    static let value = "self_serve_cab_request"
}
