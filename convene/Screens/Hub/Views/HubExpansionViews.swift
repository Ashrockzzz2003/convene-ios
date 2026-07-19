import SwiftUI

struct AllVenuesView: View {
    let venues: [Venue]
    @State private var query = ""

    var body: some View {
        List(filtered) { venue in
            NavigationLink(value: HubRoute.venue(venue.id)) {
                Label {
                    VStack(alignment: .leading) {
                        Text(venue.name)
                        Text(venue.description ?? venue.vertical.displayName)
                            .font(.caption).foregroundStyle(.secondary)
                    }
                } icon: { Image(systemName: venue.vertical.systemImage).foregroundStyle(venue.vertical.tint) }
            }
        }
        .searchable(text: $query, prompt: "Search venues")
        .navigationTitle("All Venues")
    }

    private var filtered: [Venue] {
        query.isEmpty ? venues : venues.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            ($0.description?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }
}

struct AllEventsView: View {
    let events: [HubEventItem]
    @State private var query = ""

    var body: some View {
        List(filtered) { item in
            NavigationLink(value: HubRoute.event(item)) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.event.name)
                    Text("\(item.venueName) · \(item.event.statusSummary)")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .searchable(text: $query, prompt: "Search events")
        .navigationTitle("All Events")
    }

    private var filtered: [HubEventItem] {
        query.isEmpty ? events : events.filter {
            $0.event.name.localizedCaseInsensitiveContains(query) ||
            $0.venueName.localizedCaseInsensitiveContains(query)
        }
    }
}

struct StatusTimelineView: View {
    let title: String
    let statuses: [OperationalStatus]

    var body: some View {
        List(statuses) { status in
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: status.source == .ai ? "sparkles" : "person.crop.circle")
                    .foregroundStyle(status.source == .ai ? .purple : .blue)
                VStack(alignment: .leading, spacing: 5) {
                    Text(status.source.rawValue).font(.caption.weight(.semibold))
                    Text(status.message)
                    Text(status.createdAt, style: .relative).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("\(title) Status")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct NotifyComposeView: View {
    let scope: HubScope
    @State private var message = ""
    @State private var sent: [SentNotification] = []

    var body: some View {
        Form {
            Section("Compose") {
                TextField("Update for \(scope.title)", text: $message, axis: .vertical)
                Button("Send notification") {
                    let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    sent.insert(SentNotification(id: UUID(), scope: scope, message: trimmed, sentAt: .now), at: 0)
                    message = ""
                }
                .disabled(message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            Section("Sent History") {
                if sent.isEmpty {
                    Text("No notifications sent yet.").foregroundStyle(.secondary)
                }
                ForEach(sent) { item in
                    VStack(alignment: .leading) {
                        Text(item.message)
                        Text(item.sentAt, style: .relative).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Notify")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct OperationsSummaryView: View {
    let operations: VenueOperations

    var body: some View {
        Section("Operations") {
            if let sponsor = operations.sponsor { LabeledContent("Sponsor", value: sponsor) }
            if let serving = operations.foodServing { LabeledContent("Serving", value: serving) }
            if !operations.menu.isEmpty { LabeledContent("Menu", value: operations.menu.joined(separator: ", ")) }
            LabeledContent("Staff", value: operations.staffCounts.sorted { $0.key < $1.key }.map { "\($0.key) \($0.value)" }.joined(separator: " · "))
            LabeledContent("Budget", value: currency(operations.finance.budgetPaise))
            LabeledContent("Spent", value: currency(operations.finance.spentPaise))
            LabeledContent("Pending", value: currency(operations.finance.pendingPaise))
        }
    }

    private func currency(_ paise: Int) -> String {
        (Double(paise) / 100).formatted(.currency(code: "INR").precision(.fractionLength(0)))
    }
}
