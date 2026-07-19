//
//  TransportDetailViewModel.swift
//  convene
//

import Foundation
import Observation

@Observable
@MainActor
final class TransportDetailViewModel {
    var task: StaffAllotmentTask?
    var notifications: [TransportNotification] = []
    var isLoading = false
    var isMutating = false
    var errorMessage: String?

    func load(taskId: UUID, using service: TransportService) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            task = try await service.fetchTransportTask(id: taskId)
            notifications = try await service.fetchNotifications(taskId: taskId)
        } catch {
            errorMessage = "Couldn't load this cab request."
        }
    }

    func assign(
        assignment: TransportFleetAssignment,
        using service: TransportService
    ) async -> Bool {
        guard let taskId = task?.id else { return false }
        do {
            try await service.assignFleet(taskId: taskId, assignment: assignment)
            await load(taskId: taskId, using: service)
            return true
        } catch {
            errorMessage = (error as? TransportServiceError)?.errorDescription
                ?? "Couldn't assign the cab."
            return false
        }
    }

    func cancel(reason: String?, using service: TransportService) async {
        await mutate(using: service) { taskId in
            let trimmed = reason?.trimmingCharacters(in: .whitespacesAndNewlines)
            try await service.cancelRequest(
                taskId: taskId,
                reason: (trimmed?.isEmpty ?? true) ? nil : trimmed
            )
        }
    }

    func complete(using service: TransportService) async {
        await mutate(using: service) { taskId in
            try await service.completeRequest(taskId: taskId)
        }
    }

    func notify(
        audience: TransportNotifyAudience,
        message: String,
        using service: TransportService
    ) async -> Bool {
        guard let taskId = task?.id else { return false }
        isMutating = true
        errorMessage = nil
        defer { isMutating = false }

        do {
            try await service.sendNotification(
                SendTransportNotificationBody(taskId: taskId, audience: audience, message: message)
            )
            notifications = try await service.fetchNotifications(taskId: taskId)
            return true
        } catch {
            errorMessage = (error as? TransportServiceError)?.errorDescription
                ?? "Couldn't send the notification."
            return false
        }
    }

    private func mutate(
        using service: TransportService,
        _ operation: (UUID) async throws -> Void
    ) async {
        guard let taskId = task?.id else { return }
        isMutating = true
        errorMessage = nil
        defer { isMutating = false }

        do {
            try await operation(taskId)
            await load(taskId: taskId, using: service)
        } catch {
            errorMessage = (error as? TransportServiceError)?.errorDescription
                ?? "Couldn't update this request."
        }
    }
}
