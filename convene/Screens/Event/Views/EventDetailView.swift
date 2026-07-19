//
//  EventDetailView.swift
//  convene
//

import SwiftUI

struct EventDetailView: View {
    @Environment(AppState.self) private var appState

    let event: VenueEvent
    let venueName: String

    var body: some View {
        let operations = MockHubOperations.event(event)
        List {
            Section("Overview") {
                NavigationLink(value: HubRoute.venue(event.venueId)) {
                    LabeledContent("Hall", value: venueName)
                }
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
                LabeledContent("Attendees", value: "\(operations.attendeeCount)")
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
                                .foregroundStyle(.secondary)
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
                    LabeledContent(
                        "Staff",
                        value: operations.staffCounts.sorted { $0.key < $1.key }
                            .map { "\($0.key) \($0.value)" }
                            .joined(separator: " · ")
                    )
                }
                LabeledContent("Speaker cabs", value: operations.cabStatus)
                LabeledContent("Stay", value: operations.accommodationStatus)
                LabeledContent("Posters", value: operations.posterSummary)
            }

            Section("Finance") {
                LabeledContent("Budget", value: currency(operations.finance.budgetPaise))
                LabeledContent("Spent", value: currency(operations.finance.spentPaise))
                LabeledContent("Pending", value: currency(operations.finance.pendingPaise))
            }

            Section {
                NavigationLink("View status timeline", value: HubRoute.eventTimeline(HubEventItem(event: event, venueName: venueName)))
                NavigationLink("Notify attendees & staff", value: HubRoute.notify(.event(event.id, event.name)))
            }
        }
        .navigationTitle(event.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func currency(_ paise: Int) -> String {
        (Double(paise) / 100).formatted(.currency(code: "INR").precision(.fractionLength(0)))
    }
}
