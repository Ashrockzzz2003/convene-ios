//
//  StaffMember.swift
//  convene
//

import Foundation

nonisolated enum StaffCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case collegeStaff = "COLLEGE_STAFF"
    case student = "STUDENT"
    case other = "OTHER"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .collegeStaff: "College staff"
        case .student: "Student"
        case .other: "Other"
        }
    }
}

nonisolated struct StaffMember: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    var name: String
    var email: String
    var phone: String
    var category: StaffCategory
    var verticals: Set<Vertical>
    var isAvailable: Bool

    init(
        id: UUID = UUID(),
        name: String,
        email: String,
        phone: String = "",
        category: StaffCategory,
        verticals: Set<Vertical> = [],
        isAvailable: Bool = true
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.phone = phone
        self.category = category
        self.verticals = verticals
        self.isAvailable = isAvailable
    }
}

nonisolated enum StaffAssignmentTarget: Hashable, Codable, Sendable {
    case venue(UUID)
    case event(UUID)

    var id: UUID {
        switch self {
        case .venue(let id), .event(let id): id
        }
    }

    var typeLabel: String {
        switch self {
        case .venue: "Venue"
        case .event: "Event"
        }
    }
}

nonisolated struct StaffAssignment: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    var staffID: UUID
    var target: StaffAssignmentTarget
    var role: String
    var startTime: Date?
    var endTime: Date?
    var status: StaffAllotmentStatus

    init(
        id: UUID = UUID(),
        staffID: UUID,
        target: StaffAssignmentTarget,
        role: String,
        startTime: Date? = nil,
        endTime: Date? = nil,
        status: StaffAllotmentStatus = .upcoming
    ) {
        self.id = id
        self.staffID = staffID
        self.target = target
        self.role = role
        self.startTime = startTime
        self.endTime = endTime
        self.status = status
    }
}
