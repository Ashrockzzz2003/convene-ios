//
//  MainTabView.swift
//  convene
//
//  Authenticated shell with bottom tab navigation.
//

import SwiftUI

enum MainTab: String, CaseIterable, Identifiable {
    case hub
    case transport
    case accommodation
    case finance
    case posters

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hub: "Hub"
        case .transport: "Transport"
        case .accommodation: "Stay"
        case .finance: "Finance"
        case .posters: "PR"
        }
    }

    var systemImage: String {
        switch self {
        case .hub: "square.grid.2x2.fill"
        case .transport: "car.fill"
        case .accommodation: "bed.double.fill"
        case .finance: "indianrupeesign.circle.fill"
        case .posters: "megaphone.fill"
        }
    }
}

struct MainTabView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedTab: MainTab = .hub

    var body: some View {
        TabView(selection: $selectedTab) {
            HubView()
                .tabItem {
                    Label(MainTab.hub.title, systemImage: MainTab.hub.systemImage)
                }
                .tag(MainTab.hub)

            TransportView()
                .tabItem {
                    Label(MainTab.transport.title, systemImage: MainTab.transport.systemImage)
                }
                .tag(MainTab.transport)

            AccommodationView(service: appState.accommodationService)
                .tabItem {
                    Label(MainTab.accommodation.title, systemImage: MainTab.accommodation.systemImage)
                }
                .tag(MainTab.accommodation)

            FinanceView(service: appState.financeService)
                .tabItem {
                    Label(MainTab.finance.title, systemImage: MainTab.finance.systemImage)
                }
                .tag(MainTab.finance)

            PostersView(service: appState.posterService)
                .tabItem {
                    Label(MainTab.posters.title, systemImage: MainTab.posters.systemImage)
                }
                .tag(MainTab.posters)
        }
        .tint(Color.conveneAccent)
    }
}

#if DEBUG
/// Preview-only shell that embeds sync-seeded tab roots so RenderPreview
/// captures populated UI instead of "Loading…" spinners.
struct MainTabPreview: View {
    var body: some View {
        TabView {
            HubView(previewViewModel: seededHubViewModel)
                .tabItem {
                    Label(MainTab.hub.title, systemImage: MainTab.hub.systemImage)
                }

            NavigationStack {
                CabsAdminView(previewViewModel: seededCabsViewModel)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.conveneBackground)
                    .navigationTitle("Transport")
            }
            .tabItem {
                Label(MainTab.transport.title, systemImage: MainTab.transport.systemImage)
            }

            AccommodationView(previewViewModel: seededStayViewModel)
                .tabItem {
                    Label(MainTab.accommodation.title, systemImage: MainTab.accommodation.systemImage)
                }

            FinanceView(previewViewModel: seededFinanceViewModel)
                .tabItem {
                    Label(MainTab.finance.title, systemImage: MainTab.finance.systemImage)
                }

            PostersView(previewViewModel: seededPostersViewModel)
                .tabItem {
                    Label(MainTab.posters.title, systemImage: MainTab.posters.systemImage)
                }
        }
        .tint(Color.conveneAccent)
    }

    private var seededHubViewModel: HubViewModel {
        let viewModel = HubViewModel()
        viewModel.venues = MockVenueCatalog.allVenues()
        viewModel.events = MockVenueCatalog.allEvents()
        return viewModel
    }

    private var seededCabsViewModel: CabsAdminViewModel {
        let viewModel = CabsAdminViewModel()
        viewModel.tasks = MockTransportService.previewTasks()
        return viewModel
    }

    private var seededStayViewModel: AccommodationViewModel {
        let viewModel = AccommodationViewModel(
            service: MockAccommodationService(),
            currentUserID: AccommodationMockIDs.currentUser
        )
        viewModel.pools = MockAccommodationService.previewPools()
        viewModel.myStatus = MockAccommodationService.previewMyStatus()
        return viewModel
    }

    private var seededFinanceViewModel: FinanceViewModel {
        let seed = MockFinanceService.previewSeed()
        let viewModel = FinanceViewModel(service: MockFinanceService())
        viewModel.procurements = seed.procurements
        viewModel.bills = seed.bills
        return viewModel
    }

    private var seededPostersViewModel: PostersListViewModel {
        let viewModel = PostersListViewModel()
        viewModel.posters = MockPosterSeed.posters
        viewModel.venues = MockPosterSeed.venueRefs
        viewModel.hasLoadedOnce = true
        return viewModel
    }
}
#endif

#Preview {
    let state = AppState()
    state.handleSignedIn(User(email: "you@example.com"))
    return MainTabPreview()
        .environment(state)
}
