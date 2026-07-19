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
    @State private var showsAccount = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxl) {
                    VenuesSectionView(
                        venues: viewModel.venues,
                        isLoading: viewModel.isLoading
                    )

                    EventsSectionView(
                        events: viewModel.events,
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
            .hubNavigationDestinations()
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    NavigationLink {
                        StaffDirectoryView(service: appState.staffService)
                    } label: {
                        Label("Staff", systemImage: "person.2.fill")
                    }

                    Button {
                        showsAccount = true
                    } label: {
                        Label("Account", systemImage: "person.crop.circle")
                    }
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
}

#Preview {
    let state = AppState()
    state.handleSignedIn(User(email: "you@example.com"))
    return HubView()
        .environment(state)
}
