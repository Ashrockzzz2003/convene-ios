//
//  ProcurementDetailView.swift
//  convene
//

import SwiftUI

struct ProcurementDetailView: View {
    @Environment(AppState.self) private var appState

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

            Section("Operations") {
                NavigationLink {
                    StatusTimelineEditorView(
                        target: .procurement(item.id),
                        title: "\(item.title) Status",
                        service: appState.statusUpdateService
                    )
                } label: {
                    Label("Status updates", systemImage: "clock.arrow.circlepath")
                }
            }
        }
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
