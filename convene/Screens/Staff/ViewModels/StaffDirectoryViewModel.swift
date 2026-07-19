//
//  StaffDirectoryViewModel.swift
//  convene
//

import Observation
import Foundation

@Observable
@MainActor
final class StaffDirectoryViewModel {
    var members: [StaffMember] = []
    var query = ""
    var category: StaffCategory?
    var isLoading = false
    var errorMessage: String?

    func load(using service: StaffService) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            members = try await service.listMembers(query: query, category: category)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ member: StaffMember, using service: StaffService) async {
        do {
            try await service.deleteMember(id: member.id)
            await load(using: service)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
