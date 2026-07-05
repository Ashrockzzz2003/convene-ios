//
//  ProfileView.swift
//  convene
//
//  Account tab — session info and sign out.
//

import SwiftUI

struct ProfileView: View {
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
            .navigationTitle("Profile")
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
    return ProfileView()
        .environment(state)
}
