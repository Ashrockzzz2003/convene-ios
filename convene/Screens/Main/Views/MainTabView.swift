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
        case .posters: "Posters"
        }
    }

    var systemImage: String {
        switch self {
        case .hub: "square.grid.2x2.fill"
        case .transport: "car.fill"
        case .accommodation: "bed.double.fill"
        case .finance: "indianrupeesign.circle.fill"
        case .posters: "photo.on.rectangle.angled"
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

#Preview {
    let state = AppState()
    state.handleSignedIn(User(email: "you@example.com"))
    return MainTabView()
        .environment(state)
}
