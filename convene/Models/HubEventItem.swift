//
//  HubEventItem.swift
//  convene
//
//  Event plus venue context for Hub list navigation.
//

import Foundation

struct HubEventItem: Identifiable, Hashable {
    let event: VenueEvent
    let venueName: String

    var id: UUID { event.id }

    func hash(into hasher: inout Hasher) {
        hasher.combine(event.id)
    }

    static func == (lhs: HubEventItem, rhs: HubEventItem) -> Bool {
        lhs.event.id == rhs.event.id
    }
}
