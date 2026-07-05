//
//  DesignAsset.swift
//  convene
//

import Foundation

struct DesignAsset: Identifiable, Equatable, Codable {
    let id: UUID
    let venueId: UUID
    let title: String
    let posterType: String
    let isApproved: Bool

    init(
        id: UUID = UUID(),
        venueId: UUID,
        title: String,
        posterType: String = "BANNER",
        isApproved: Bool = false
    ) {
        self.id = id
        self.venueId = venueId
        self.title = title
        self.posterType = posterType
        self.isApproved = isApproved
    }
}
