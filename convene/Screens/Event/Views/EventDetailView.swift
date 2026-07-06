//
//  EventDetailView.swift
//  convene
//

import SwiftUI

struct EventDetailView: View {
    let event: VenueEvent
    let venueName: String

    var body: some View {
        List {
            Section("Event") {
                LabeledContent("Venue", value: venueName)
                if let description = event.description {
                    LabeledContent("Description", value: description)
                }
                if let start = event.startTime {
                    LabeledContent("Starts", value: start.formatted(date: .abbreviated, time: .shortened))
                }
                if let end = event.endTime {
                    LabeledContent("Ends", value: end.formatted(date: .abbreviated, time: .shortened))
                }
                LabeledContent("Speakers", value: "\(event.speakerCount)")
            }

            Section("Status") {
                Text(event.statusSummary)
            }
        }
        .navigationTitle(event.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
