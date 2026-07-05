//
//  VenueDetail.swift
//  convene
//
//  Aggregated venue payload for the detail / drill-down screen.
//

import Foundation

struct VenueDetail: Equatable {
    let venue: Venue
    let statusUpdatesSummary: String
    let events: [VenueEvent]
    let staffAllotments: [StaffAllotment]
    let procurements: [ProcurementItem]
    let designAssets: [DesignAsset]

    var staffAllotmentCount: Int { staffAllotments.count }
    var procurementCount: Int { procurements.count }

    /// Primary list section title — depends on venue type.
    var primarySectionTitle: String {
        switch venue.vertical {
        case .hall: "Events"
        case .transport: "Routes & Runs"
        case .food: "Stalls & Service"
        case .sponsor: "Sponsor Operations"
        case .pr: "PR Tasks"
        default: "Operations"
        }
    }

    /// Whether this venue type gets a dedicated primary entity list (events, etc.).
    var showsPrimarySection: Bool {
        venue.vertical == .hall && !events.isEmpty
    }
}
