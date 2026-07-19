//
//  VenuesSectionView.swift
//  convene
//
//  Horizontal scrolling list of venue cards — first section on the Hub screen.
//

import SwiftUI

struct VenuesSectionView: View {
    let venues: [Venue]
    var isLoading: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            sectionHeader

            if isLoading && venues.isEmpty {
                loadingPlaceholder
            } else if venues.isEmpty {
                emptyState
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.Spacing.md) {
                        ForEach(venues) { venue in
                            NavigationLink(value: HubRoute.venue(venue.id)) {
                                VenueCard(venue: venue)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                }
                .scrollClipDisabled()
            }
        }
    }

    private var sectionHeader: some View {
        HStack {
            Label("Venues", systemImage: "building.2")
                .font(.title3.weight(.medium))
                .foregroundStyle(Color.conveneTextPrimary)

            Spacer()

            if !venues.isEmpty {
                NavigationLink("See All", value: HubRoute.allVenues)
                    .font(.subheadline.weight(.semibold))
                Text("\(venues.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.conveneTextSecondary)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Color.conveneField, in: Capsule())
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
    }

    private var loadingPlaceholder: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.md) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous)
                        .fill(Color.conveneSurface)
                        .frame(width: Theme.Size.venueCardWidth, height: 220)
                        .overlay {
                            ProgressView()
                        }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Venues", systemImage: "building.2")
        } description: {
            Text("Venues will appear here once they're set up.")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xl)
    }
}

#Preview {
    NavigationStack {
        VenuesSectionView(venues: MockVenueCatalog.allVenues())
            .hubNavigationDestinations()
    }
    .environment(AppState())
}
