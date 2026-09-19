//
//  HubView.swift
//  convene
//
//  The Hub tab — compact horizontal venue and event collections using
//  the same card anatomy as the rest of the app.
//

import SwiftUI

struct HubView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel: HubViewModel
    @State private var searchText = ""
    @State private var showsAccount = false

    init() {
        _viewModel = State(initialValue: HubViewModel())
    }

    /// Synchronous preview entry — skips async loading entirely.
    init(previewViewModel: HubViewModel) {
        _viewModel = State(initialValue: previewViewModel)
    }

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
                    hubContent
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

    private var hubContent: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Theme.Spacing.xxl) {
                if let errorMessage = viewModel.errorMessage {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .font(.subheadline)
                        .foregroundStyle(Color.googleRed)
                        .padding(Theme.Spacing.lg)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .conveneFormSurface()
                        .padding(.horizontal, Theme.Spacing.lg)
                }

                horizontalVenueSection
                horizontalEventSection
            }
            .padding(.vertical, Theme.Spacing.lg)
        }
    }

    private var horizontalVenueSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            sectionHeader("Venues", count: filteredVenues.count, viewAllRoute: .allVenues)

            if filteredVenues.isEmpty {
                emptySection("No Venues", systemImage: "building.2")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: Theme.Spacing.md) {
                        ForEach(filteredVenues) { venue in
                            NavigationLink(value: HubRoute.venue(venue.id)) {
                                HubVenueCard(venue: venue)
                            }
                            .buttonStyle(.plain)
                            .containerRelativeFrame(
                                .horizontal,
                                count: 9,
                                span: 4,
                                spacing: Theme.Spacing.md
                            )
                        }
                    }
                    .scrollTargetLayout()
                }
                .contentMargins(.horizontal, Theme.Spacing.lg, for: .scrollContent)
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    private var horizontalEventSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            sectionHeader("Events", count: filteredEvents.count, viewAllRoute: .allEvents)

            if filteredEvents.isEmpty {
                emptySection("No Events", systemImage: "calendar")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: Theme.Spacing.md) {
                        ForEach(filteredEvents) { item in
                            NavigationLink(value: HubRoute.event(item)) {
                                HubEventCard(item: item)
                            }
                            .buttonStyle(.plain)
                            .containerRelativeFrame(
                                .horizontal,
                                count: 9,
                                span: 4,
                                spacing: Theme.Spacing.md
                            )
                        }
                    }
                    .scrollTargetLayout()
                }
                .contentMargins(.horizontal, Theme.Spacing.lg, for: .scrollContent)
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    private func sectionHeader(_ title: String, count: Int, viewAllRoute: HubRoute) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Color.conveneTextPrimary)

            Text("\(count)")
                .font(.subheadline)
                .foregroundStyle(Color.conveneTextTertiary)

            Spacer()

            NavigationLink(value: viewAllRoute) {
                HStack(spacing: Theme.Spacing.xs) {
                    Text("View All")
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.conveneAccent)
            }
            .accessibilityLabel("View all \(title.lowercased())")
        }
        .padding(.horizontal, Theme.Spacing.lg)
    }

    private func emptySection(_ title: String, systemImage: String) -> some View {
        ContentUnavailableView(
            title,
            systemImage: systemImage,
            description: Text(
                searchText.isEmpty
                    ? "Items will appear here when available."
                    : "Nothing matches “\(searchText)”."
            )
        )
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.lg)
    }
}

// MARK: - Cards

private struct HubVenueCard: View {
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
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, minHeight: 180, alignment: .leading)
        .conveneCardSurface()
    }
}

private struct HubEventCard: View {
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
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, minHeight: 180, alignment: .leading)
        .conveneCardSurface()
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
    let viewModel = HubViewModel()
    viewModel.venues = MockVenueCatalog.allVenues()
    viewModel.events = MockVenueCatalog.allEvents()
    return HubView(previewViewModel: viewModel)
        .environment(state)
}
