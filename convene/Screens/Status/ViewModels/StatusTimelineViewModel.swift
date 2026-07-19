//
//  StatusTimelineViewModel.swift
//  convene
//

import Observation
import Foundation

@Observable
@MainActor
final class StatusTimelineViewModel {
    var entries: [StatusUpdateEntry] = []
    var isLoading = false
    var errorMessage: String?

    func load(target: StatusTarget, using service: StatusUpdateService) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            entries = try await service.list(for: target)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(
        _ entry: StatusUpdateEntry,
        target: StatusTarget,
        using service: StatusUpdateService
    ) async {
        do {
            try await service.delete(id: entry.id, target: target)
            await load(target: target, using: service)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
