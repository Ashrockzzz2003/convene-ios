//
//  WelcomeView.swift
//  convene
//
//  Unauthenticated landing screen. Presents the branding and opens the
//  Apple-style sign-in bottom sheet.
//

import SwiftUI

struct WelcomeView: View {
    @State private var showSignIn = false

    var body: some View {
        ZStack {
            Color.conveneBackground
                .ignoresSafeArea()

            VStack(spacing: Theme.Spacing.xl) {
                Spacer()

                PulsingDottedLogo(diameter: 132)

                VStack(spacing: Theme.Spacing.md) {
                    Text(AppInfo.name)
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.conveneTextPrimary)

                    if AppInfo.hasTagline {
                        Text(AppInfo.tagline)
                            .font(.title3)
                            .foregroundStyle(Color.conveneTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                }

                Spacer()

                PrimaryButton(title: "Sign In", systemImage: "arrow.right", iconEdge: .trailing) {
                    showSignIn = true
                }
                .padding(.horizontal, Theme.Spacing.xl)
                .padding(.bottom, Theme.Spacing.sm)
            }
            .padding(.bottom, Theme.Spacing.xl)
        }
        .sheet(isPresented: $showSignIn) {
            SignInSheet()
        }
    }
}

#Preview {
    WelcomeView()
        .environment(AppState())
}
