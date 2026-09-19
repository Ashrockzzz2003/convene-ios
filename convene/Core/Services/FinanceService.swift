//
//  FinanceService.swift
//  convene
//

import Foundation

enum FinanceServiceError: LocalizedError {
    case procurementNotFound
    case billNotFound
    case commentNotFound
    case invalidTransition

    var errorDescription: String? {
        switch self {
        case .procurementNotFound: "The procurement could not be found."
        case .billNotFound: "The bill could not be found."
        case .commentNotFound: "The comment could not be found."
        case .invalidTransition: "This workflow action is no longer available."
        }
    }
}

protocol FinanceService: Sendable {
    func fetchProcurements() async throws -> [FinanceProcurement]
    func fetchBills() async throws -> [FinanceBill]
    func setProcurementStatus(id: UUID, status: FinanceWorkflowStatus) async throws
    func addComment(procurementID: UUID, body: String, authorName: String) async throws
    func editComment(procurementID: UUID, commentID: UUID, body: String) async throws
    func removeComment(procurementID: UUID, commentID: UUID) async throws
    func createBill(_ draft: BillDraft) async throws
    func updateBill(id: UUID, draft: BillDraft) async throws
    func cancelBill(id: UUID) async throws
}

actor MockFinanceService: FinanceService {
    private var procurements: [FinanceProcurement]
    private var bills: [FinanceBill]

    init() {
        let seed = Self.seed()
        procurements = seed.procurements
        bills = seed.bills
    }

    func fetchProcurements() async throws -> [FinanceProcurement] {
        await pause()
        return procurements.sorted { $0.updatedAt > $1.updatedAt }
    }

    func fetchBills() async throws -> [FinanceBill] {
        await pause()
        return bills.sorted { $0.updatedAt > $1.updatedAt }
    }

    func setProcurementStatus(id: UUID, status: FinanceWorkflowStatus) async throws {
        guard let index = procurements.firstIndex(where: { $0.id == id }) else {
            throw FinanceServiceError.procurementNotFound
        }
        guard procurements[index].status == .pendingApproval,
              status == .approved || status == .rejected else {
            throw FinanceServiceError.invalidTransition
        }

        let now = Date.now
        procurements[index].status = status
        procurements[index].updatedAt = now
        procurements[index].timeline.insert(
            FinanceTimelineEvent(
                id: UUID(),
                title: status == .approved ? "Procurement approved" : "Procurement rejected",
                detail: "Finance workflow updated",
                occurredAt: now
            ),
            at: 0
        )
    }

    func addComment(procurementID: UUID, body: String, authorName: String) async throws {
        guard let index = procurements.firstIndex(where: { $0.id == procurementID }) else {
            throw FinanceServiceError.procurementNotFound
        }
        let now = Date.now
        procurements[index].comments.insert(
            FinanceComment(
                id: UUID(),
                authorName: authorName,
                body: body,
                version: 1,
                createdAt: now,
                updatedAt: now
            ),
            at: 0
        )
        procurements[index].updatedAt = now
    }

    func editComment(procurementID: UUID, commentID: UUID, body: String) async throws {
        guard let procurementIndex = procurements.firstIndex(where: { $0.id == procurementID }) else {
            throw FinanceServiceError.procurementNotFound
        }
        guard let commentIndex = procurements[procurementIndex].comments.firstIndex(where: { $0.id == commentID }) else {
            throw FinanceServiceError.commentNotFound
        }
        let now = Date.now
        procurements[procurementIndex].comments[commentIndex].body = body
        procurements[procurementIndex].comments[commentIndex].version += 1
        procurements[procurementIndex].comments[commentIndex].updatedAt = now
        procurements[procurementIndex].updatedAt = now
    }

    func removeComment(procurementID: UUID, commentID: UUID) async throws {
        guard let procurementIndex = procurements.firstIndex(where: { $0.id == procurementID }) else {
            throw FinanceServiceError.procurementNotFound
        }
        guard procurements[procurementIndex].comments.contains(where: { $0.id == commentID }) else {
            throw FinanceServiceError.commentNotFound
        }
        procurements[procurementIndex].comments.removeAll { $0.id == commentID }
        procurements[procurementIndex].updatedAt = .now
    }

    func createBill(_ draft: BillDraft) async throws {
        let now = Date.now
        let bill = FinanceBill(
            id: UUID(),
            procurementID: draft.procurementID,
            billNumber: draft.billNumber,
            vendorName: draft.vendorName,
            amount: draft.amount,
            issuedOn: draft.issuedOn,
            dueOn: draft.dueOn,
            status: draft.status,
            notes: draft.notes,
            createdAt: now,
            updatedAt: now
        )
        bills.append(bill)
        link(bill: bill, to: draft.procurementID, at: now)
    }

    func updateBill(id: UUID, draft: BillDraft) async throws {
        guard let index = bills.firstIndex(where: { $0.id == id }) else {
            throw FinanceServiceError.billNotFound
        }
        let previousProcurementID = bills[index].procurementID
        let now = Date.now
        bills[index].procurementID = draft.procurementID
        bills[index].billNumber = draft.billNumber
        bills[index].vendorName = draft.vendorName
        bills[index].amount = draft.amount
        bills[index].issuedOn = draft.issuedOn
        bills[index].dueOn = draft.dueOn
        bills[index].status = draft.status
        bills[index].notes = draft.notes
        bills[index].updatedAt = now

        if previousProcurementID != draft.procurementID {
            unlink(billID: id, from: previousProcurementID)
            link(bill: bills[index], to: draft.procurementID, at: now)
        }
    }

    func cancelBill(id: UUID) async throws {
        guard let index = bills.firstIndex(where: { $0.id == id }) else {
            throw FinanceServiceError.billNotFound
        }
        bills[index].status = .cancelled
        bills[index].updatedAt = .now
    }

    private func pause() async {
        try? await Task.sleep(for: .milliseconds(180))
    }

    private func link(bill: FinanceBill, to procurementID: UUID?, at date: Date) {
        guard let procurementID,
              let index = procurements.firstIndex(where: { $0.id == procurementID }) else { return }
        if !procurements[index].linkedBillIDs.contains(bill.id) {
            procurements[index].linkedBillIDs.append(bill.id)
        }
        procurements[index].timeline.insert(
            FinanceTimelineEvent(
                id: UUID(),
                title: "Bill linked",
                detail: bill.billNumber,
                occurredAt: date
            ),
            at: 0
        )
        procurements[index].updatedAt = date
    }

    private func unlink(billID: UUID, from procurementID: UUID?) {
        guard let procurementID,
              let index = procurements.firstIndex(where: { $0.id == procurementID }) else { return }
        procurements[index].linkedBillIDs.removeAll { $0 == billID }
        procurements[index].updatedAt = .now
    }

    /// Public seed for SwiftUI previews (first frame, no await).
    static func previewSeed() -> (procurements: [FinanceProcurement], bills: [FinanceBill]) { seed() }

    private static func seed() -> (procurements: [FinanceProcurement], bills: [FinanceBill]) {
        let procurementA = UUID(uuidString: "FA000001-0000-4000-8000-000000000001")!
        let procurementB = UUID(uuidString: "FA000002-0000-4000-8000-000000000002")!
        let procurementC = UUID(uuidString: "FA000003-0000-4000-8000-000000000003")!
        let billA = UUID(uuidString: "FB000001-0000-4000-8000-000000000001")!
        let billB = UUID(uuidString: "FB000002-0000-4000-8000-000000000002")!
        let now = Date.now

        let bills = [
            FinanceBill(
                id: billA,
                procurementID: procurementA,
                billNumber: "INV-2026-041",
                vendorName: "Lotus Event Rentals",
                amount: Money(paise: 18_750_000),
                issuedOn: now.addingTimeInterval(-864_000),
                dueOn: now.addingTimeInterval(1_728_000),
                status: .submitted,
                notes: "Stage and lighting advance.",
                createdAt: now.addingTimeInterval(-864_000),
                updatedAt: now.addingTimeInterval(-172_800)
            ),
            FinanceBill(
                id: billB,
                procurementID: procurementB,
                billNumber: "CAT-7782",
                vendorName: "Saffron Kitchens",
                amount: Money(paise: 8_420_000),
                issuedOn: now.addingTimeInterval(-1_296_000),
                dueOn: now.addingTimeInterval(-86_400),
                status: .paid,
                notes: "Final catering settlement.",
                createdAt: now.addingTimeInterval(-1_296_000),
                updatedAt: now.addingTimeInterval(-259_200)
            ),
        ]

        let procurements = [
            FinanceProcurement(
                id: procurementA,
                title: "Main stage lighting",
                purpose: "Lighting rig and control desk for the closing ceremony.",
                category: "Production",
                venueName: "Grand Auditorium",
                requestedBy: "Ananya Rao",
                vendorName: "Lotus Event Rentals",
                amount: Money(paise: 18_750_000),
                neededBy: now.addingTimeInterval(604_800),
                status: .pendingApproval,
                comments: [
                    FinanceComment(
                        id: UUID(uuidString: "FC000001-0000-4000-8000-000000000001")!,
                        authorName: "Finance Desk",
                        body: "Please confirm that transport is included in the quote.",
                        version: 2,
                        createdAt: now.addingTimeInterval(-259_200),
                        updatedAt: now.addingTimeInterval(-172_800)
                    ),
                ],
                timeline: [
                    FinanceTimelineEvent(
                        id: UUID(uuidString: "FD000001-0000-4000-8000-000000000001")!,
                        title: "Sent for approval",
                        detail: "Submitted by Ananya Rao",
                        occurredAt: now.addingTimeInterval(-345_600)
                    ),
                    FinanceTimelineEvent(
                        id: UUID(uuidString: "FD000002-0000-4000-8000-000000000002")!,
                        title: "Procurement created",
                        detail: nil,
                        occurredAt: now.addingTimeInterval(-432_000)
                    ),
                ],
                linkedBillIDs: [billA],
                createdAt: now.addingTimeInterval(-432_000),
                updatedAt: now.addingTimeInterval(-172_800)
            ),
            FinanceProcurement(
                id: procurementB,
                title: "Volunteer catering",
                purpose: "Lunch and refreshments for 240 volunteers.",
                category: "Food",
                venueName: "Convention Centre",
                requestedBy: "Rahul Menon",
                vendorName: "Saffron Kitchens",
                amount: Money(paise: 8_420_000),
                neededBy: now.addingTimeInterval(259_200),
                status: .approved,
                comments: [],
                timeline: [
                    FinanceTimelineEvent(
                        id: UUID(uuidString: "FD000003-0000-4000-8000-000000000003")!,
                        title: "Procurement approved",
                        detail: "Approved by Finance Desk",
                        occurredAt: now.addingTimeInterval(-604_800)
                    ),
                ],
                linkedBillIDs: [billB],
                createdAt: now.addingTimeInterval(-1_209_600),
                updatedAt: now.addingTimeInterval(-259_200)
            ),
            FinanceProcurement(
                id: procurementC,
                title: "Directional signage",
                purpose: "Weatherproof wayfinding signs across the campus.",
                category: "Design",
                venueName: "All venues",
                requestedBy: "Meera Shah",
                vendorName: "Northstar Prints",
                amount: Money(paise: 3_680_000),
                neededBy: now.addingTimeInterval(864_000),
                status: .rejected,
                comments: [],
                timeline: [
                    FinanceTimelineEvent(
                        id: UUID(uuidString: "FD000004-0000-4000-8000-000000000004")!,
                        title: "Procurement rejected",
                        detail: "Revised vendor quotes requested",
                        occurredAt: now.addingTimeInterval(-86_400)
                    ),
                ],
                linkedBillIDs: [],
                createdAt: now.addingTimeInterval(-691_200),
                updatedAt: now.addingTimeInterval(-86_400)
            ),
        ]
        return (procurements, bills)
    }
}
