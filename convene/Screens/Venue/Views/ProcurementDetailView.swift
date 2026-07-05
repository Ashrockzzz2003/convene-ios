//
//  ProcurementDetailView.swift
//  convene
//

import SwiftUI

struct ProcurementDetailView: View {
    let item: ProcurementItem
    let venueName: String

    var body: some View {
        List {
            Section("Procurement") {
                LabeledContent("Venue", value: venueName)
                LabeledContent("Vertical", value: item.type.displayName)
                LabeledContent("Amount", value: item.formattedAmount)
                LabeledContent("Approval", value: item.isApproved ? "Approved" : "Pending")
            }
        }
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
