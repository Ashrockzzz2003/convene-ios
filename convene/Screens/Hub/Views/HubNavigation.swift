//
//  HubNavigation.swift
//  convene
//
//  Shared navigation destinations for Hub venue and event drill-downs.
//

import SwiftUI

extension View {
    func hubVenueNavigationDestinations() -> some View {
        navigationDestination(for: UUID.self) { venueId in
            VenueDetailView(venueId: venueId)
        }
    }

    func hubEventNavigationDestinations() -> some View {
        navigationDestination(for: HubEventItem.self) { item in
            EventDetailView(event: item.event, venueName: item.venueName)
        }
    }

    func hubNavigationDestinations() -> some View {
        hubVenueNavigationDestinations()
            .hubEventNavigationDestinations()
            .navigationDestination(for: HubRoute.self) { route in
                switch route {
                case .venue(let id):
                    VenueDetailView(venueId: id)
                case .event(let item):
                    EventDetailView(event: item.event, venueName: item.venueName)
                case .allVenues:
                    AllVenuesView()
                case .allEvents:
                    AllEventsView()
                case .venueTimeline(let id, let name):
                    if let detail = MockVenueCatalog.detail(for: id) {
                        HubStatusDestination(
                            target: .venue(id),
                            title: name,
                            statuses: MockHubOperations.venueTimeline(for: detail)
                        )
                    } else {
                        ContentUnavailableView(
                            "Status unavailable",
                            systemImage: "exclamationmark.triangle"
                        )
                    }
                case .eventTimeline(let item):
                    HubStatusDestination(
                        target: .event(item.event.id),
                        title: item.event.name,
                        statuses: MockHubOperations.eventTimeline(for: item.event)
                    )
                case .notify(let scope):
                    HubNotifyDestination(scope: scope)
                }
            }
    }
}

private struct HubStatusDestination: View {
    @Environment(AppState.self) private var appState

    let target: StatusTarget
    let title: String
    let statuses: [OperationalStatus]

    var body: some View {
        StatusTimelineEditorView(
            target: target,
            title: "\(title) Status",
            service: appState.statusUpdateService,
            initialEntries: statuses.map { status in
                StatusUpdateEntry(
                    id: status.id,
                    target: target,
                    message: status.message,
                    category: .info,
                    source: status.source == .ai ? .aiGenerated : .manual,
                    authorName: status.source == .ai ? nil : "Operations team",
                    createdAt: status.createdAt,
                    updatedAt: status.createdAt
                )
            }
        )
    }
}

private struct HubNotifyDestination: View {
    @Environment(AppState.self) private var appState
    let scope: HubScope

    var body: some View {
        NotifyView(
            scope: notificationScope,
            title: scope.title,
            service: appState.notifyService
        )
    }

    private var notificationScope: NotificationScope {
        switch scope {
        case .venue(let id, _): .venue(id)
        case .event(let id, _): .event(id)
        }
    }
}

/// Preloads venue detail synchronously so SwiftUI previews don't need async
/// environment + `.task` wiring (which can trap in the preview shell).
struct VenueDetailPreview: View {
    let detail: VenueDetail

    var body: some View {
        NavigationStack {
            VenueDetailView(previewDetail: detail)
                .environment(AppState())
        }
    }
}

#if DEBUG
extension VenueDetailView {
    static func preview(_ detail: VenueDetail) -> some View {
        VenueDetailPreview(detail: detail)
    }
}
#endif
