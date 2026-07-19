//
//  StaffAllotmentDetailView.swift
//  convene
//

import SwiftUI

struct StaffAllotmentDetailView: View {
    @Environment(AppState.self) private var appState

    let allotment: StaffAllotment
    let venueName: String

    var body: some View {
        List {
            Section("Allotment") {
                LabeledContent("Venue", value: venueName)
                LabeledContent("Type", value: allotment.type.displayName)
                LabeledContent("Status", value: allotment.status.displayName)
                if let assignee = allotment.assigneeName {
                    LabeledContent("Assigned to", value: assignee)
                }
                if let description = allotment.description {
                    LabeledContent("Notes", value: description)
                }
            }

            if allotment.startTime != nil || allotment.endTime != nil {
                Section("Schedule") {
                    if let start = allotment.startTime {
                        LabeledContent("Starts", value: start.formatted(date: .abbreviated, time: .shortened))
                    }
                    if let end = allotment.endTime {
                        LabeledContent("Ends", value: end.formatted(date: .abbreviated, time: .shortened))
                    }
                }
            }

            Section("Operations") {
                NavigationLink {
                    StatusTimelineEditorView(
                        target: .staffAssignment(allotment.id),
                        title: "\(allotment.title) Status",
                        service: appState.statusUpdateService
                    )
                } label: {
                    Label("Status updates", systemImage: "clock.arrow.circlepath")
                }
            }
        }
        .navigationTitle(allotment.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
