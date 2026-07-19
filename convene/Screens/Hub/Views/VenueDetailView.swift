//
//  VenueDetailView.swift
//  convene
//
//  Venue drill-down — overview, events, staff, status, and notify.
//  Finance and PR live in their own tabs, so they are not duplicated here.
//

import SwiftUI

struct VenueDetailView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel: VenueDetailViewModel

    init(venueId: UUID) {
        _viewModel = State(initialValue: VenueDetailViewModel(venueId: venueId))
    }

    /// Synchronous preview entry — skips async loading entirely.
    init(previewDetail: VenueDetail) {
        let viewModel = VenueDetailViewModel(venueId: previewDetail.venue.id)
        viewModel.detail = previewDetail
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            if let detail = viewModel.detail {
                detailList(detail)
            } else if viewModel.isLoading {
                ProgressView("Loading venue…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ContentUnavailableView {
                    Label("Venue Unavailable", systemImage: "building.2")
                } description: {
                    Text(viewModel.errorMessage ?? "Something went wrong.")
                }
            }
        }
        .background(Color.conveneBackground)
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(viewModel.detail?.venue.name ?? "Venue")
        .refreshable {
            await viewModel.load(using: appState.venueService)
        }
        .task {
            if viewModel.detail == nil {
                await viewModel.load(using: appState.venueService)
            }
        }
    }

    private func detailList(_ detail: VenueDetail) -> some View {
        let venue = detail.venue
        let vertical = venue.vertical

        return List {
            Section {
                HStack(spacing: Theme.Spacing.md) {
                    Image(systemName: vertical.systemImage)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(vertical.tint)
                        .frame(width: 44, height: 44)
                        .background(
                            vertical.tint.opacity(0.12),
                            in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                        )
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(vertical.displayName)
                            .font(.body.weight(.medium))
                            .foregroundStyle(Color.conveneTextPrimary)
                        Text(venue.countSummary)
                            .font(.caption)
                            .foregroundStyle(Color.conveneTextSecondary)
                    }

                    Spacer()
                }

                if let description = venue.description, !description.isEmpty {
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(Color.conveneTextSecondary)
                }

                if let update = venue.latestStatusUpdate {
                    Label(update.message, systemImage: "clock.arrow.circlepath")
                        .font(.footnote)
                        .foregroundStyle(Color.conveneTextSecondary)
                }
            }

            if detail.showsPrimarySection {
                Section {
                    ForEach(detail.events) { event in
                        NavigationLink {
                            EventDetailView(event: event, venueName: venue.name)
                        } label: {
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(event.name)
                                    .font(.body.weight(.medium))
                                if let start = event.startTime {
                                    Text(start.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(Color.conveneTextSecondary)
                                }
                            }
                            .padding(.vertical, Theme.Spacing.xxs)
                        }
                    }
                } header: {
                    HStack {
                        Text(detail.primarySectionTitle)
                        Spacer()
                        Text("\(detail.events.count)")
                    }
                }
            }

            Section("Staff") {
                NavigationLink {
                    StaffAssignmentsView(
                        target: .venue(venue.id),
                        title: "\(venue.name) Staff",
                        service: appState.staffService
                    )
                } label: {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Assignments")
                            Text("\(detail.staffAllotmentCount) on the roster")
                                .font(.caption)
                                .foregroundStyle(Color.conveneTextSecondary)
                        }
                    } icon: {
                        Image(systemName: "person.2.fill")
                            .foregroundStyle(Color.conveneAccent)
                    }
                }
            }

            Section("Operations") {
                NavigationLink(value: HubRoute.venueTimeline(venue.id, venue.name)) {
                    Label("Status updates", systemImage: "clock.arrow.circlepath")
                }
                NavigationLink(value: HubRoute.notify(.venue(venue.id, venue.name))) {
                    Label("Notify venue team", systemImage: "paperplane.fill")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }
}

#if DEBUG
#Preview("Main Auditorium") {
    if let detail = MockVenueCatalog.detail(for: MockVenueCatalog.hallId) {
        VenueDetailView.preview(detail)
    }
}
#endif
