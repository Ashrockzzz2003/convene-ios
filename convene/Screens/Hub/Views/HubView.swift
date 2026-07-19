//
//  HubView.swift
//  convene
//
//  The Hub tab — venues and upcoming events in the same Stay-style
//  inset-grouped list used across the rest of the app.
//

import SwiftUI

struct HubView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = HubViewModel()
    @State private var searchText = ""
    @State private var showsAccount = false

    private var filteredVenues: [Venue] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return viewModel.venues }
        return viewModel.venues.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || ($0.description?.localizedCaseInsensitiveContains(query) ?? false)
                || $0.vertical.displayName.localizedCaseInsensitiveContains(query)
        }
    }

    private var filteredEvents: [HubEventItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return viewModel.events }
        return viewModel.events.filter {
            $0.event.name.localizedCaseInsensitiveContains(query)
                || $0.venueName.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.venues.isEmpty && viewModel.events.isEmpty {
                    ProgressView("Loading hub…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    hubList
                }
            }
            .background(Color.conveneBackground)
            .navigationTitle("Hub")
            .searchable(text: $searchText, prompt: "Venues or events")
            .hubNavigationDestinations()
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    NavigationLink {
                        StaffDirectoryView(service: appState.staffService)
                    } label: {
                        Image(systemName: "person.2.fill")
                    }
                    .accessibilityLabel("Staff directory")

                    Button {
                        showsAccount = true
                    } label: {
                        Image(systemName: "person.crop.circle")
                    }
                    .accessibilityLabel("Account")
                }
            }
            .refreshable {
                await viewModel.load(using: appState.venueService)
            }
            .task {
                if viewModel.venues.isEmpty && viewModel.events.isEmpty {
                    await viewModel.load(using: appState.venueService)
                }
            }
            .sheet(isPresented: $showsAccount) {
                AccountSheet()
            }
        }
    }

    private var hubList: some View {
        List {
            if let errorMessage = viewModel.errorMessage {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.googleRed)
                }
            }

            Section {
                if filteredVenues.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(filteredVenues) { venue in
                        NavigationLink(value: HubRoute.venue(venue.id)) {
                            HubVenueRow(venue: venue)
                        }
                    }
                }
            } header: {
                HStack {
                    Text("Venues")
                    Spacer()
                    Text("\(filteredVenues.count)")
                }
            }

            Section {
                if filteredEvents.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(filteredEvents) { item in
                        NavigationLink(value: HubRoute.event(item)) {
                            HubEventRow(item: item)
                        }
                    }
                }
            } header: {
                HStack {
                    Text("Events")
                    Spacer()
                    Text("\(filteredEvents.count)")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }
}

// MARK: - Rows

private struct HubVenueRow: View {
    let venue: Venue

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(venue.name)
                        .font(.headline)
                        .foregroundStyle(Color.conveneTextPrimary)

                    Label(venue.vertical.displayName, systemImage: venue.vertical.systemImage)
                        .font(.caption)
                        .foregroundStyle(venue.vertical.tint)
                }

                Spacer()

                if let update = venue.latestStatusUpdate {
                    Text(update.createdAt, style: .relative)
                        .font(.caption2)
                        .foregroundStyle(Color.conveneTextTertiary)
                }
            }

            if let description = venue.description, !description.isEmpty {
                Text(description)
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .lineLimit(2)
            }

            Divider()

            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "clock.arrow.circlepath")
                Text(venue.latestStatusUpdate?.message ?? "No status update yet")
                    .lineLimit(1)
            }
            .font(.caption)
            .foregroundStyle(Color.conveneTextTertiary)
        }
        .padding(.vertical, Theme.Spacing.sm)
    }
}

private struct HubEventRow: View {
    let item: HubEventItem

    private var event: VenueEvent { item.event }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(event.name)
                        .font(.headline)
                        .foregroundStyle(Color.conveneTextPrimary)

                    Label(item.venueName, systemImage: "mappin.and.ellipse")
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                        .lineLimit(1)
                }

                Spacer()

                if let start = event.startTime {
                    Text(start, style: .time)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.conveneAccent)
                }
            }

            HStack(spacing: Theme.Spacing.xl) {
                if let start = event.startTime {
                    HubMetric(
                        title: "When",
                        value: start.formatted(date: .abbreviated, time: .omitted)
                    )
                }
                if event.speakerCount > 0 {
                    HubMetric(title: "Speakers", value: "\(event.speakerCount)")
                }
            }

            Divider()

            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "clock.arrow.circlepath")
                Text(event.statusSummary)
                    .lineLimit(1)
            }
            .font(.caption)
            .foregroundStyle(Color.conveneTextTertiary)
        }
        .padding(.vertical, Theme.Spacing.sm)
    }
}

private struct HubMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(.caption)
                .foregroundStyle(Color.conveneTextTertiary)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.conveneTextPrimary)
                .lineLimit(1)
        }
    }
}

#Preview {
    let state = AppState()
    state.handleSignedIn(User(email: "you@example.com"))
    return HubView()
        .environment(state)
}
