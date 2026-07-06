//
//  TransportConstants.swift
//  convene
//
//  Mirrors backend TRANSPORT_* constants.
//

import Foundation

enum TransportPickupLocation: String, Codable, CaseIterable, Identifiable {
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
}

enum TransportCarType: String, Codable, CaseIterable, Identifiable {
    case amrita = "AMRITA"
    case redTaxi = "RED_TAXI"
    case other = "OTHER"

    var id: String { rawValue }

    var displayName: String {
        rawValue.replacingOccurrences(of: "_", with: " ")
    }
}

enum SelfServeCabRequestKind {
    static let value = "self_serve_cab_request"
}
