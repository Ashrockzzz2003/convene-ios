//
//  HubView.swift
//  convene
//
//  The Hub tab — operational overview. Venues is the first section.
//

import SwiftUI

struct HubView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = HubViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxl) {
                    VenuesSectionView(
                        venues: viewModel.venues,
                        isLoading: viewModel.isLoading
                    )

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .padding(.horizontal, Theme.Spacing.lg)
                    }
                }
                .padding(.vertical, Theme.Spacing.lg)
            }
            .background(Color.conveneBackground)
            .navigationTitle("Hub")
            .hubVenueNavigationDestinations()
            .refreshable {
                await viewModel.loadVenues(using: appState.venueService)
            }
            .task {
                if viewModel.venues.isEmpty {
                    await viewModel.loadVenues(using: appState.venueService)
                }
            }
        }
    }
}

#Preview {
    let state = AppState()
    state.handleSignedIn(User(email: "you@example.com"))
    return HubView()
        .environment(state)
}
