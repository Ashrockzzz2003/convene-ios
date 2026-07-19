//
//  AccountSheet.swift
//  convene
//

import SwiftUI

struct AccountSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: Theme.Spacing.md) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(Color.conveneAccent)
                            .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text(appState.currentUser?.displayName ?? "Convene user")
                                .font(.headline)
                            Text(appState.currentUser?.email ?? "")
                                .font(.subheadline)
                                .foregroundStyle(Color.conveneTextSecondary)
                        }
                    }
                    .padding(.vertical, Theme.Spacing.xs)
                }

                Section {
                    Button(role: .destructive) {
                        dismiss()
                        appState.signOut()
                    } label: {
                        Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle("Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    let state = AppState()
    state.handleSignedIn(User(email: "you@example.com", displayName: "Alex"))
    return AccountSheet()
        .environment(state)
}
