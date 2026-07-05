//
//  HubNavigation.swift
//  convene
//
//  Shared navigation destinations for Hub → Venue drill-down.
//

import SwiftUI

extension View {
    func hubVenueNavigationDestinations() -> some View {
        navigationDestination(for: UUID.self) { venueId in
            VenueDetailView(venueId: venueId)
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
