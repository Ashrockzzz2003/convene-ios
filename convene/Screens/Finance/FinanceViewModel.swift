//
//  FinanceViewModel.swift
//  convene
//

import Foundation
import Observation

@Observable
@MainActor
final class FinanceViewModel {
    enum Section: String, CaseIterable, Identifiable {
        case procurements = "Procurements"
        case bills = "Bills"

        var id: String { rawValue }
    }

    private let service: any FinanceService

    var selectedSection = Section.procurements
    var searchText = ""
    var statusFilter: FinanceWorkflowStatus?
    var procurements: [FinanceProcurement] = []
    var bills: [FinanceBill] = []
    var isLoading = false
    var errorMessage: String?

    init(service: any FinanceService) {
        self.service = service
    }

    var filteredProcurements: [FinanceProcurement] {
        procurements.filter { procurement in
            let matchesStatus = statusFilter == nil || procurement.status == statusFilter
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty
                || procurement.title.localizedCaseInsensitiveContains(query)
                || procurement.vendorName.localizedCaseInsensitiveContains(query)
                || procurement.venueName.localizedCaseInsensitiveContains(query)
                || procurement.requestedBy.localizedCaseInsensitiveContains(query)
            return matchesStatus && matchesSearch
        }
    }

    var filteredBills: [FinanceBill] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return bills }
        return bills.filter {
            $0.billNumber.localizedCaseInsensitiveContains(query)
                || $0.vendorName.localizedCaseInsensitiveContains(query)
        }
    }

    func procurement(id: UUID) -> FinanceProcurement? {
        procurements.first { $0.id == id }
    }

    func bill(id: UUID) -> FinanceBill? {
        bills.first { $0.id == id }
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let loadedProcurements = service.fetchProcurements()
            async let loadedBills = service.fetchBills()
            procurements = try await loadedProcurements
            bills = try await loadedBills
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func setStatus(_ status: FinanceWorkflowStatus, procurementID: UUID) async {
        await perform {
            try await service.setProcurementStatus(id: procurementID, status: status)
        }
    }

    func addComment(_ body: String, procurementID: UUID) async {
        await perform {
            try await service.addComment(
                procurementID: procurementID,
                body: body.trimmingCharacters(in: .whitespacesAndNewlines),
                authorName: "Finance Desk"
            )
        }
    }

    func editComment(_ body: String, procurementID: UUID, commentID: UUID) async {
        await perform {
            try await service.editComment(
                procurementID: procurementID,
                commentID: commentID,
                body: body.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        }
    }

    func removeComment(procurementID: UUID, commentID: UUID) async {
        await perform {
            try await service.removeComment(procurementID: procurementID, commentID: commentID)
        }
    }

    func createBill(_ draft: BillDraft) async -> Bool {
        await perform {
            try await service.createBill(draft)
        }
    }

    func updateBill(id: UUID, draft: BillDraft) async -> Bool {
        await perform {
            try await service.updateBill(id: id, draft: draft)
        }
    }

    func cancelBill(id: UUID) async {
        await perform {
            try await service.cancelBill(id: id)
        }
    }

    @discardableResult
    private func perform(_ operation: () async throws -> Void) async -> Bool {
        errorMessage = nil
        do {
            try await operation()
            async let loadedProcurements = service.fetchProcurements()
            async let loadedBills = service.fetchBills()
            procurements = try await loadedProcurements
            bills = try await loadedBills
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
