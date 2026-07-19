//
//  EventsSectionView.swift
//  convene
//
//  Horizontal scrolling list of upcoming events on the Hub screen.
//

import SwiftUI

struct EventsSectionView: View {
    let events: [HubEventItem]
    var isLoading: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            sectionHeader

            if isLoading && events.isEmpty {
                loadingPlaceholder
            } else if events.isEmpty {
                emptyState
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.Spacing.md) {
                        ForEach(events) { item in
                            NavigationLink(value: HubRoute.event(item)) {
                                EventCard(item: item)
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
            Label("Events", systemImage: "calendar")
                .font(.title3.weight(.medium))
                .foregroundStyle(Color.conveneTextPrimary)

            Spacer()

            if !events.isEmpty {
                NavigationLink("See All", value: HubRoute.allEvents)
                    .font(.subheadline.weight(.semibold))
                Text("\(events.count)")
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
                        .frame(width: Theme.Size.venueCardWidth, height: 200)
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
            Label("No Events", systemImage: "calendar")
        } description: {
            Text("Upcoming hall events will appear here.")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xl)
    }
}

#Preview {
    NavigationStack {
        EventsSectionView(events: MockVenueCatalog.allEvents())
            .hubNavigationDestinations()
    }
}
