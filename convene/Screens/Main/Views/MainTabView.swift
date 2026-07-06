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
    case profile

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hub: "Hub"
        case .transport: "Transport"
        case .profile: "Profile"
        }
    }

    var systemImage: String {
        switch self {
        case .hub: "square.grid.2x2.fill"
        case .transport: "car.fill"
        case .profile: "person.crop.circle"
        }
    }
}

struct MainTabView: View {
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

            ProfileView()
                .tabItem {
                    Label(MainTab.profile.title, systemImage: MainTab.profile.systemImage)
                }
                .tag(MainTab.profile)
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
