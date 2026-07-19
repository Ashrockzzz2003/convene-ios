//
//  AccommodationViewModels.swift
//  convene
//

import Foundation
import Observation

@Observable
@MainActor
final class AccommodationViewModel {
    var pools: [AccommodationPool] = []
    var myStatus: SelfAccommodationStatus?
    var isLoading = false
    var errorMessage: String?

    let service: any AccommodationService
    let currentUserID: UUID

    init(service: any AccommodationService, currentUserID: UUID) {
        self.service = service
        self.currentUserID = currentUserID
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let pools = service.fetchPools()
            async let status = service.fetchMyStatus(userID: currentUserID)
            (self.pools, myStatus) = try await (pools, status)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

@Observable
@MainActor
final class AccommodationPoolViewModel {
    var pool: AccommodationPool?
    var isLoading = false
    var errorMessage: String?

    let poolID: UUID
    let service: any AccommodationService

    init(poolID: UUID, service: any AccommodationService) {
        self.poolID = poolID
        self.service = service
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            pool = try await service.fetchPool(id: poolID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveRoom(_ draft: AccommodationRoomDraft, roomID: UUID?) async -> Bool {
        do {
            if let roomID {
                try await service.updateRoom(roomID, in: poolID, draft: draft)
            } else {
                try await service.createRoom(in: poolID, draft: draft)
            }
            await load()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func deleteRoom(_ roomID: UUID) async -> Bool {
        do {
            try await service.deleteRoom(roomID, in: poolID)
            await load()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}

@Observable
@MainActor
final class AccommodationRoomViewModel {
    var room: AccommodationRoom
    var isWorking = false
    var errorMessage: String?

    let poolID: UUID
    let service: any AccommodationService

    init(room: AccommodationRoom, poolID: UUID, service: any AccommodationService) {
        self.room = room
        self.poolID = poolID
        self.service = service
    }

    func refresh() async {
        do {
            let pool = try await service.fetchPool(id: poolID)
            if let updated = pool.rooms.first(where: { $0.id == room.id }) {
                room = updated
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func assign(_ draft: RoomAllotmentDraft) async -> Bool {
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }

        do {
            try await service.assignRoom(room.id, in: poolID, draft: draft)
            await refresh()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func unassign(_ allotmentID: UUID) async {
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }

        do {
            try await service.unassign(allotmentID, from: room.id, in: poolID)
            await refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

@Observable
@MainActor
final class AccommodationRequestViewModel {
    var draft = AccommodationRequestDraft()
    var isSubmitting = false
    var errorMessage: String?

    var canSubmit: Bool {
        let hasGuest = draft.requestFor == .myself || (
            !draft.guestName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !draft.guestEmail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        )
        return hasGuest && draft.checkOut > draft.checkIn && !isSubmitting
    }

    func submit(using service: any AccommodationService, requesterID: UUID) async -> Bool {
        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            try await service.submitRequest(draft, requesterID: requesterID)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
