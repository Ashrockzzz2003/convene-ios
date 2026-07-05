//
//  ProcurementItem.swift
//  convene
//

import Foundation

struct ProcurementItem: Identifiable, Equatable, Codable {
    let id: UUID
    let venueId: UUID
    let title: String
    let amountPaise: Int
    let type: Vertical
    let isApproved: Bool

    var amountInRupees: Double { Double(amountPaise) / 100 }

    var formattedAmount: String {
        amountInRupees.formatted(.currency(code: "INR").precision(.fractionLength(0...2)))
    }

    init(
        id: UUID = UUID(),
        venueId: UUID,
        title: String,
        amountPaise: Int,
        type: Vertical,
        isApproved: Bool = false
    ) {
        self.id = id
        self.venueId = venueId
        self.title = title
        self.amountPaise = amountPaise
        self.type = type
        self.isApproved = isApproved
    }
}
