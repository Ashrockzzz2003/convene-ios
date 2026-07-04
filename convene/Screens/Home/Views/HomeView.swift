//
//  HomeView.swift
//  convene
//
//  Placeholder authenticated home. This is where the main app experience will
//  be built out — for now it confirms the session and offers sign out.
//

import SwiftUI

struct HomeView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.lg) {
                PulsingDottedLogo(diameter: 96)

                Text("Welcome to \(AppInfo.name)")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.conveneTextPrimary)

                if let email = appState.currentUser?.email {
                    Text(email)
                        .font(.callout)
                        .foregroundStyle(Color.conveneTextSecondary)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.conveneBackground)
            .navigationTitle(AppInfo.name)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        appState.signOut()
                    } label: {
                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                    .tint(Color.conveneAccent)
                }
            }
        }
    }
}

#Preview {
    let state = AppState()
    state.handleSignedIn(User(email: "you@example.com"))
    return HomeView()
        .environment(state)
}
