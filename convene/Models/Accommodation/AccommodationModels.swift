//
//  AccommodationModels.swift
//  convene
//

import Foundation

enum AccommodationRoomType: String, CaseIterable, Codable, Identifiable, Sendable {
    case single = "Single"
    case twin = "Twin"
    case triple = "Triple"
    case dormitory = "Dormitory"
    case suite = "Suite"

    nonisolated var id: Self { self }
}

enum AccommodationPoolStatus: String, CaseIterable, Codable, Sendable {
    case ready = "Ready"
    case fillingFast = "Filling fast"
    case full = "Full"
    case attention = "Needs attention"
}

struct AccommodationGuest: Identifiable, Equatable, Codable, Sendable {
    let id: UUID
    var name: String
    var email: String
    var phone: String?
}

struct RoomAllotment: Identifiable, Equatable, Codable, Sendable {
    let id: UUID
    let guest: AccommodationGuest
    let allottedAt: Date
    var notes: String?
}

struct AccommodationRoom: Identifiable, Equatable, Codable, Sendable {
    let id: UUID
    var number: String
    var floor: String
    var type: AccommodationRoomType
    var capacity: Int
    var notes: String
    var allotments: [RoomAllotment]

    nonisolated var availableBeds: Int {
        max(0, capacity - allotments.count)
    }

    nonisolated var occupancyLabel: String {
        "\(allotments.count)/\(capacity) allotted"
    }
}

struct AccommodationPool: Identifiable, Equatable, Codable, Sendable {
    let id: UUID
    var name: String
    var location: String
    var status: AccommodationPoolStatus
    var latestStatus: String
    var updatedAt: Date
    var rooms: [AccommodationRoom]

    nonisolated var roomCount: Int { rooms.count }
    nonisolated var allottedCount: Int { rooms.reduce(0) { $0 + $1.allotments.count } }
    nonisolated var capacity: Int { rooms.reduce(0) { $0 + $1.capacity } }
    nonisolated var roomTypes: String {
        let values = Set(rooms.map(\.type.rawValue)).sorted()
        return values.isEmpty ? "No room types" : values.joined(separator: " · ")
    }
}

struct AccommodationRoomDraft: Equatable, Sendable {
    var number = ""
    var floor = ""
    var type: AccommodationRoomType = .twin
    var capacity = 2
    var notes = ""

    init() {}

    init(room: AccommodationRoom) {
        number = room.number
        floor = room.floor
        type = room.type
        capacity = room.capacity
        notes = room.notes
    }
}

struct RoomAllotmentDraft: Equatable, Sendable {
    var guestName = ""
    var email = ""
    var phone = ""
    var notes = ""
}

enum AccommodationRequestFor: String, CaseIterable, Identifiable, Sendable {
    case myself = "Myself"
    case someoneElse = "On behalf"

    nonisolated var id: Self { self }
}

struct AccommodationRequestDraft: Equatable, Sendable {
    var requestFor: AccommodationRequestFor = .myself
    var guestName = ""
    var guestEmail = ""
    var guestPhone = ""
    var preferredType: AccommodationRoomType = .twin
    var checkIn = Date()
    var checkOut = Calendar.current.date(byAdding: .day, value: 2, to: Date()) ?? Date()
    var notes = ""
}

enum SelfAccommodationState: String, Codable, Sendable {
    case notRequested = "Not requested"
    case requested = "Request pending"
    case allotted = "Room allotted"
}

struct SelfAccommodationStatus: Equatable, Codable, Sendable {
    var state: SelfAccommodationState
    var poolName: String?
    var roomNumber: String?
    var checkIn: Date?
    var checkOut: Date?
    var updatedAt: Date
}

enum AccommodationMockIDs {
    nonisolated static let currentUser = UUID(uuidString: "AC000001-0000-4000-8000-000000000001")!
    nonisolated static let northPool = UUID(uuidString: "AC100001-0000-4000-8000-000000000001")!
    nonisolated static let gardenPool = UUID(uuidString: "AC100002-0000-4000-8000-000000000002")!
    nonisolated static let room101 = UUID(uuidString: "AC200001-0000-4000-8000-000000000001")!
    nonisolated static let room102 = UUID(uuidString: "AC200002-0000-4000-8000-000000000002")!
    nonisolated static let room201 = UUID(uuidString: "AC200003-0000-4000-8000-000000000003")!
}
