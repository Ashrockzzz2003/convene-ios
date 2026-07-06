//
//  CabsAdminViewModel.swift
//  convene
//

import Observation
import SwiftUI

@Observable
@MainActor
final class CabsAdminViewModel {
    var tasks: [StaffAllotmentTask] = []
    var isLoading = false
    var errorMessage: String?

    func load(using service: CabService) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            tasks = try await service.fetchTransportTasks()
        } catch {
            errorMessage = "Couldn't load cab requests."
        }
    }

    func assign(
        taskId: UUID,
        assignment: TransportFleetAssignment,
        using service: CabService
    ) async -> Bool {
        do {
            try await service.assignFleet(taskId: taskId, assignment: assignment)
            await load(using: service)
            return true
        } catch {
            errorMessage = "Couldn't assign the cab."
            return false
        }
    }
}
