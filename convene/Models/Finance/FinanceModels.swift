//
//  FinanceModels.swift
//  convene
//

import Foundation
import SwiftUI

enum FinanceWorkflowStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case draft
    case pendingApproval
    case approved
    case rejected
    case cancelled

    var id: String { rawValue }

    var title: String {
        switch self {
        case .draft: "Draft"
        case .pendingApproval: "Pending"
        case .approved: "Approved"
        case .rejected: "Rejected"
        case .cancelled: "Cancelled"
        }
    }

    var systemImage: String {
        switch self {
        case .draft: "doc"
        case .pendingApproval: "clock"
        case .approved: "checkmark.circle.fill"
        case .rejected: "xmark.circle.fill"
        case .cancelled: "slash.circle"
        }
    }

    var tint: Color {
        switch self {
        case .draft: .secondary
        case .pendingApproval: .orange
        case .approved: .green
        case .rejected: .red
        case .cancelled: .gray
        }
    }
}

enum BillStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case draft
    case submitted
    case paid
    case cancelled

    var id: String { rawValue }

    var title: String {
        rawValue.capitalized
    }
}

struct FinanceComment: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let authorName: String
    var body: String
    var version: Int
    let createdAt: Date
    var updatedAt: Date
}

struct FinanceTimelineEvent: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let title: String
    let detail: String?
    let occurredAt: Date
}

struct FinanceProcurement: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var title: String
    var purpose: String
    var category: String
    var venueName: String
    var requestedBy: String
    var vendorName: String
    var amount: Money
    var neededBy: Date
    var status: FinanceWorkflowStatus
    var comments: [FinanceComment]
    var timeline: [FinanceTimelineEvent]
    var linkedBillIDs: [UUID]
    let createdAt: Date
    var updatedAt: Date
}

struct FinanceBill: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var procurementID: UUID?
    var billNumber: String
    var vendorName: String
    var amount: Money
    var issuedOn: Date
    var dueOn: Date
    var status: BillStatus
    var notes: String
    let createdAt: Date
    var updatedAt: Date
}

struct BillDraft: Sendable {
    var procurementID: UUID?
    var billNumber = ""
    var vendorName = ""
    var amount = Money(paise: 0)
    var issuedOn = Date.now
    var dueOn = Calendar.current.date(byAdding: .day, value: 30, to: .now) ?? .now
    var status = BillStatus.draft
    var notes = ""

    init() {}

    init(bill: FinanceBill) {
        procurementID = bill.procurementID
        billNumber = bill.billNumber
        vendorName = bill.vendorName
        amount = bill.amount
        issuedOn = bill.issuedOn
        dueOn = bill.dueOn
        status = bill.status
        notes = bill.notes
    }
}
