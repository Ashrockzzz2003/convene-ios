//
//  HubBrowseViews.swift
//  convene
//
//  "View all" destinations for the Hub carousels — full vertical,
//  searchable lists of venues and events in the shared Stay style.
//

import SwiftUI

struct AllVenuesView: View {
    @Environment(AppState.self) private var appState

    @State private var venues: [Venue] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""

    private var filtered: [Venue] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return venues }
        return venues.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || ($0.description?.localizedCaseInsensitiveContains(query) ?? false)
                || $0.vertical.displayName.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        List {
            if let errorMessage {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.googleRed)
                }
            }

            Section {
                if filtered.isEmpty && !isLoading {
                    ContentUnavailableView.search(text: searchText)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(filtered) { venue in
                        NavigationLink(value: HubRoute.venue(venue.id)) {
                            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                                Text(venue.name)
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(Color.conveneTextPrimary)

                                Label(
                                    venue.description ?? venue.vertical.displayName,
                                    systemImage: venue.vertical.systemImage
                                )
                                .font(.caption)
                                .foregroundStyle(Color.conveneTextSecondary)
                                .lineLimit(2)
                            }
                            .padding(.vertical, Theme.Spacing.xxs)
                        }
                    }
                }
            } header: {
                HStack {
                    Text("Venues")
                    Spacer()
                    Text("\(filtered.count)")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.conveneBackground)
        .overlay {
            if isLoading && venues.isEmpty {
                ProgressView("Loading venues…")
            }
        }
        .navigationTitle("All Venues")
        .searchable(text: $searchText, prompt: "Search venues")
        .task {
            if venues.isEmpty {
                await load()
            }
        }
        .refreshable {
            await load()
        }
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            venues = try await appState.venueService.fetchVenues()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct AllEventsView: View {
    @Environment(AppState.self) private var appState

    @State private var events: [HubEventItem] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""

    private var filtered: [HubEventItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return events }
        return events.filter {
            $0.event.name.localizedCaseInsensitiveContains(query)
                || $0.venueName.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        List {
            if let errorMessage {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.googleRed)
                }
            }

            Section {
                if filtered.isEmpty && !isLoading {
                    ContentUnavailableView.search(text: searchText)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(filtered) { item in
                        NavigationLink(value: HubRoute.event(item)) {
                            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                                Text(item.event.name)
                                    .font(.body.weight(.medium))
                                    .foregroundStyle(Color.conveneTextPrimary)

                                Label(item.venueName, systemImage: "mappin.and.ellipse")
                                    .font(.caption)
                                    .foregroundStyle(Color.conveneTextSecondary)
                                    .lineLimit(1)

                                if let start = item.event.startTime {
                                    Text(start.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(Color.conveneTextTertiary)
                                }
                            }
                            .padding(.vertical, Theme.Spacing.xxs)
                        }
                    }
                }
            } header: {
                HStack {
                    Text("Events")
                    Spacer()
                    Text("\(filtered.count)")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.conveneBackground)
        .overlay {
            if isLoading && events.isEmpty {
                ProgressView("Loading events…")
            }
        }
        .navigationTitle("All Events")
        .searchable(text: $searchText, prompt: "Search events")
        .task {
            if events.isEmpty {
                await load()
            }
        }
        .refreshable {
            await load()
        }
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            events = try await appState.venueService.fetchUpcomingEvents()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview("All Venues") {
    NavigationStack {
        AllVenuesView()
            .hubNavigationDestinations()
    }
    .environment(AppState())
}

#Preview("All Events") {
    NavigationStack {
        AllEventsView()
            .hubNavigationDestinations()
    }
    .environment(AppState())
}
