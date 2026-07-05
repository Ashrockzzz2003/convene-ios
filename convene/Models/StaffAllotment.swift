//
//  StaffAllotment.swift
//  convene
//

import Foundation

struct StaffAllotment: Identifiable, Equatable, Codable {
    let id: UUID
    let venueId: UUID
    let title: String
    let description: String?
    let type: Vertical
    let status: StaffAllotmentStatus
    let assigneeName: String?
    let startTime: Date?
    let endTime: Date?

    init(
        id: UUID = UUID(),
        venueId: UUID,
        title: String,
        description: String? = nil,
        type: Vertical,
        status: StaffAllotmentStatus = .upcoming,
        assigneeName: String? = nil,
        startTime: Date? = nil,
        endTime: Date? = nil
    ) {
        self.id = id
        self.venueId = venueId
        self.title = title
        self.description = description
        self.type = type
        self.status = status
        self.assigneeName = assigneeName
        self.startTime = startTime
        self.endTime = endTime
    }
}
