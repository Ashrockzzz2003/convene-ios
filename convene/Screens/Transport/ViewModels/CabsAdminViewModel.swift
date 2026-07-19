//
//  CabsAdminViewModel.swift
//  convene
//

import Foundation
import Observation

@Observable
@MainActor
final class CabsAdminViewModel {
    var tasks: [StaffAllotmentTask] = []
    var statusFilter: TransportRequestStatus?
    var isLoading = false
    var errorMessage: String?

    var filteredTasks: [StaffAllotmentTask] {
        guard let statusFilter else { return tasks }
        return tasks.filter { $0.transportStatus == statusFilter }
    }

    func count(for status: TransportRequestStatus?) -> Int {
        guard let status else { return tasks.count }
        return tasks.filter { $0.transportStatus == status }.count
    }

    func load(using service: TransportService) async {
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
        using service: TransportService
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
