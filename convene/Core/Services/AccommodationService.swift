//
//  AccommodationService.swift
//  convene
//

import Foundation

protocol AccommodationService: Sendable {
    func fetchPools() async throws -> [AccommodationPool]
    func fetchPool(id: UUID) async throws -> AccommodationPool
    func createRoom(in poolID: UUID, draft: AccommodationRoomDraft) async throws
    func updateRoom(_ roomID: UUID, in poolID: UUID, draft: AccommodationRoomDraft) async throws
    func deleteRoom(_ roomID: UUID, in poolID: UUID) async throws
    func assignRoom(_ roomID: UUID, in poolID: UUID, draft: RoomAllotmentDraft) async throws
    func unassign(_ allotmentID: UUID, from roomID: UUID, in poolID: UUID) async throws
    func fetchMyStatus(userID: UUID) async throws -> SelfAccommodationStatus
    func submitRequest(_ draft: AccommodationRequestDraft, requesterID: UUID) async throws
}

enum AccommodationServiceError: LocalizedError {
    case notFound
    case duplicateRoom
    case roomFull
    case duplicateGuest
    case invalidDates

    var errorDescription: String? {
        switch self {
        case .notFound:
            "That stay record could not be found."
        case .duplicateRoom:
            "A room with this number already exists in the pool."
        case .roomFull:
            "This room is already at capacity."
        case .duplicateGuest:
            "This guest is already assigned to the room."
        case .invalidDates:
            "Check-out must be later than check-in."
        }
    }
}

actor MockAccommodationService: AccommodationService {
    private var pools: [AccommodationPool]
    private var statuses: [UUID: SelfAccommodationStatus]

    init() {
        pools = Self.seedPools()
        statuses = [
            AccommodationMockIDs.currentUser: SelfAccommodationStatus(
                state: .allotted,
                poolName: "North Residency",
                roomNumber: "N-101",
                checkIn: Calendar.current.date(byAdding: .day, value: 1, to: .now),
                checkOut: Calendar.current.date(byAdding: .day, value: 4, to: .now),
                updatedAt: .now.addingTimeInterval(-2_400)
            )
        ]
    }

    func fetchPools() async throws -> [AccommodationPool] {
        try await delay()
        return pools.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    func fetchPool(id: UUID) async throws -> AccommodationPool {
        try await delay()
        guard let pool = pools.first(where: { $0.id == id }) else {
            throw AccommodationServiceError.notFound
        }
        return pool
    }

    func createRoom(in poolID: UUID, draft: AccommodationRoomDraft) async throws {
        try await delay()
        let poolIndex = try poolIndex(for: poolID)
        guard !pools[poolIndex].rooms.contains(where: {
            $0.number.caseInsensitiveCompare(draft.number.trimmingCharacters(in: .whitespacesAndNewlines)) == .orderedSame
        }) else {
            throw AccommodationServiceError.duplicateRoom
        }

        pools[poolIndex].rooms.append(
            AccommodationRoom(
                id: UUID(),
                number: draft.number.trimmingCharacters(in: .whitespacesAndNewlines),
                floor: draft.floor.trimmingCharacters(in: .whitespacesAndNewlines),
                type: draft.type,
                capacity: draft.capacity,
                notes: draft.notes.trimmingCharacters(in: .whitespacesAndNewlines),
                allotments: []
            )
        )
        touchPool(at: poolIndex, message: "Room \(draft.number) added")
    }

    func updateRoom(_ roomID: UUID, in poolID: UUID, draft: AccommodationRoomDraft) async throws {
        try await delay()
        let poolIndex = try poolIndex(for: poolID)
        let roomIndex = try roomIndex(for: roomID, poolIndex: poolIndex)
        let number = draft.number.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !pools[poolIndex].rooms.enumerated().contains(where: { index, room in
            index != roomIndex && room.number.caseInsensitiveCompare(number) == .orderedSame
        }) else {
            throw AccommodationServiceError.duplicateRoom
        }

        let existing = pools[poolIndex].rooms[roomIndex]
        pools[poolIndex].rooms[roomIndex] = AccommodationRoom(
            id: existing.id,
            number: number,
            floor: draft.floor.trimmingCharacters(in: .whitespacesAndNewlines),
            type: draft.type,
            capacity: max(draft.capacity, existing.allotments.count),
            notes: draft.notes.trimmingCharacters(in: .whitespacesAndNewlines),
            allotments: existing.allotments
        )
        touchPool(at: poolIndex, message: "Room \(number) updated")
    }

    func deleteRoom(_ roomID: UUID, in poolID: UUID) async throws {
        try await delay()
        let poolIndex = try poolIndex(for: poolID)
        let roomIndex = try roomIndex(for: roomID, poolIndex: poolIndex)
        let number = pools[poolIndex].rooms[roomIndex].number
        pools[poolIndex].rooms.remove(at: roomIndex)
        touchPool(at: poolIndex, message: "Room \(number) removed")
    }

    func assignRoom(_ roomID: UUID, in poolID: UUID, draft: RoomAllotmentDraft) async throws {
        try await delay()
        let poolIndex = try poolIndex(for: poolID)
        let roomIndex = try roomIndex(for: roomID, poolIndex: poolIndex)
        guard pools[poolIndex].rooms[roomIndex].availableBeds > 0 else {
            throw AccommodationServiceError.roomFull
        }
        guard !pools[poolIndex].rooms[roomIndex].allotments.contains(where: {
            $0.guest.email.caseInsensitiveCompare(draft.email) == .orderedSame
        }) else {
            throw AccommodationServiceError.duplicateGuest
        }

        let guest = AccommodationGuest(
            id: UUID(),
            name: draft.guestName.trimmingCharacters(in: .whitespacesAndNewlines),
            email: draft.email.trimmingCharacters(in: .whitespacesAndNewlines),
            phone: draft.phone.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
        )
        pools[poolIndex].rooms[roomIndex].allotments.append(
            RoomAllotment(
                id: UUID(),
                guest: guest,
                allottedAt: .now,
                notes: draft.notes.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
            )
        )
        touchPool(at: poolIndex, message: "\(guest.name) allotted to room \(pools[poolIndex].rooms[roomIndex].number)")
    }

    func unassign(_ allotmentID: UUID, from roomID: UUID, in poolID: UUID) async throws {
        try await delay()
        let poolIndex = try poolIndex(for: poolID)
        let roomIndex = try roomIndex(for: roomID, poolIndex: poolIndex)
        guard let allotmentIndex = pools[poolIndex].rooms[roomIndex].allotments.firstIndex(where: {
            $0.id == allotmentID
        }) else {
            throw AccommodationServiceError.notFound
        }
        let guestName = pools[poolIndex].rooms[roomIndex].allotments[allotmentIndex].guest.name
        pools[poolIndex].rooms[roomIndex].allotments.remove(at: allotmentIndex)
        touchPool(at: poolIndex, message: "\(guestName) unassigned")
    }

    func fetchMyStatus(userID: UUID) async throws -> SelfAccommodationStatus {
        try await delay()
        return statuses[userID] ?? SelfAccommodationStatus(
            state: .notRequested,
            updatedAt: .now
        )
    }

    func submitRequest(_ draft: AccommodationRequestDraft, requesterID: UUID) async throws {
        try await delay()
        guard draft.checkOut > draft.checkIn else {
            throw AccommodationServiceError.invalidDates
        }
        statuses[requesterID] = SelfAccommodationStatus(
            state: .requested,
            checkIn: draft.checkIn,
            checkOut: draft.checkOut,
            updatedAt: .now
        )
    }

    private func poolIndex(for id: UUID) throws -> Int {
        guard let index = pools.firstIndex(where: { $0.id == id }) else {
            throw AccommodationServiceError.notFound
        }
        return index
    }

    private func roomIndex(for id: UUID, poolIndex: Int) throws -> Int {
        guard let index = pools[poolIndex].rooms.firstIndex(where: { $0.id == id }) else {
            throw AccommodationServiceError.notFound
        }
        return index
    }

    private func touchPool(at index: Int, message: String) {
        pools[index].latestStatus = message
        pools[index].updatedAt = .now
        let available = pools[index].capacity - pools[index].allottedCount
        pools[index].status = available == 0 ? .full : (available <= 2 ? .fillingFast : .ready)
    }

    private func delay() async throws {
        try await Task.sleep(for: .milliseconds(180))
    }

    /// Public seed for SwiftUI previews (first frame, no await).
    nonisolated static func previewPools() -> [AccommodationPool] { seedPools() }

    nonisolated static func previewMyStatus() -> SelfAccommodationStatus {
        SelfAccommodationStatus(
            state: .allotted,
            poolName: "North Residency",
            roomNumber: "N-101",
            checkIn: Calendar.current.date(byAdding: .day, value: 1, to: .now),
            checkOut: Calendar.current.date(byAdding: .day, value: 4, to: .now),
            updatedAt: .now.addingTimeInterval(-2_400)
        )
    }

    nonisolated private static func seedPools() -> [AccommodationPool] {
        let guestOne = AccommodationGuest(
            id: UUID(uuidString: "AC300001-0000-4000-8000-000000000001")!,
            name: "Ananya Rao",
            email: "ananya@example.com",
            phone: "+91 98765 10001"
        )
        let guestTwo = AccommodationGuest(
            id: UUID(uuidString: "AC300002-0000-4000-8000-000000000002")!,
            name: "David Kim",
            email: "david@example.com",
            phone: nil
        )

        return [
            AccommodationPool(
                id: AccommodationMockIDs.northPool,
                name: "North Residency",
                location: "North campus · Gate 2",
                status: .fillingFast,
                latestStatus: "Two twin beds remain available",
                updatedAt: .now.addingTimeInterval(-2_400),
                rooms: [
                    AccommodationRoom(
                        id: AccommodationMockIDs.room101,
                        number: "N-101",
                        floor: "Ground floor",
                        type: .twin,
                        capacity: 2,
                        notes: "Near the reception desk",
                        allotments: [
                            RoomAllotment(
                                id: UUID(uuidString: "AC400001-0000-4000-8000-000000000001")!,
                                guest: guestOne,
                                allottedAt: .now.addingTimeInterval(-86_400),
                                notes: "Vegetarian meals"
                            )
                        ]
                    ),
                    AccommodationRoom(
                        id: AccommodationMockIDs.room102,
                        number: "N-102",
                        floor: "Ground floor",
                        type: .twin,
                        capacity: 2,
                        notes: "",
                        allotments: [
                            RoomAllotment(
                                id: UUID(uuidString: "AC400002-0000-4000-8000-000000000002")!,
                                guest: guestTwo,
                                allottedAt: .now.addingTimeInterval(-43_200)
                            )
                        ]
                    )
                ]
            ),
            AccommodationPool(
                id: AccommodationMockIDs.gardenPool,
                name: "Garden Guest House",
                location: "East garden · Block C",
                status: .ready,
                latestStatus: "All rooms inspected and ready",
                updatedAt: .now.addingTimeInterval(-7_200),
                rooms: [
                    AccommodationRoom(
                        id: AccommodationMockIDs.room201,
                        number: "G-201",
                        floor: "First floor",
                        type: .suite,
                        capacity: 2,
                        notes: "Accessible by lift",
                        allotments: []
                    ),
                    AccommodationRoom(
                        id: UUID(uuidString: "AC200004-0000-4000-8000-000000000004")!,
                        number: "G-202",
                        floor: "First floor",
                        type: .single,
                        capacity: 1,
                        notes: "",
                        allotments: []
                    )
                ]
            )
        ]
    }
}

private extension String {
    nonisolated var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
