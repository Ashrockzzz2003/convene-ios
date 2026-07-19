//
//  EventDetailView.swift
//  convene
//
//  Event drill-down — schedule overview plus the actionable operations
//  (entries, staff, status, notify). Cross-tab summaries live in their
//  own tabs rather than as duplicated read-only labels here.
//

import SwiftUI

struct EventDetailView: View {
    @Environment(AppState.self) private var appState

    let event: VenueEvent
    let venueName: String

    var body: some View {
        List {
            Section {
                if let description = event.description {
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(Color.conveneTextSecondary)
                }

                NavigationLink(value: HubRoute.venue(event.venueId)) {
                    LabeledContent("Venue", value: venueName)
                }

                if let start = event.startTime {
                    LabeledContent("Starts", value: start.formatted(date: .abbreviated, time: .shortened))
                }
                if let end = event.endTime {
                    LabeledContent("Ends", value: end.formatted(date: .abbreviated, time: .shortened))
                }

                if event.speakerCount > 0 {
                    LabeledContent("Speakers", value: "\(event.speakerCount)")
                }
            }

            Section("Operations") {
                NavigationLink {
                    EventEntriesView(event: event, service: appState.eventService)
                } label: {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Entries")
                            Text("Check in registered attendees or walk-ins")
                                .font(.caption)
                                .foregroundStyle(Color.conveneTextSecondary)
                        }
                    } icon: {
                        Image(systemName: "person.crop.circle.badge.checkmark")
                            .foregroundStyle(Color.conveneAccent)
                    }
                }

                NavigationLink {
                    StaffAssignmentsView(
                        target: .event(event.id),
                        title: "\(event.name) Staff",
                        service: appState.staffService
                    )
                } label: {
                    Label("Staff assignments", systemImage: "person.2.fill")
                }

                NavigationLink(
                    value: HubRoute.eventTimeline(
                        HubEventItem(event: event, venueName: venueName)
                    )
                ) {
                    Label("Status updates", systemImage: "clock.arrow.circlepath")
                }

                NavigationLink(value: HubRoute.notify(.event(event.id, event.name))) {
                    Label("Notify attendees & staff", systemImage: "paperplane.fill")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.conveneBackground)
        .navigationTitle(event.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
