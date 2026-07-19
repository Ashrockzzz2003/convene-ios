//
//  TransportView.swift
//  convene
//
//  Transport tab — cab requests list with a single "New" FAB menu that
//  covers both guest booking and the admin create-and-allot flow.
//

import SwiftUI

struct TransportView: View {
    @State private var showRequestCab = false
    @State private var showCreateCabTask = false
    /// Bumped after a sheet mutates data so the list reloads without losing
    /// its scroll position or selected filter.
    @State private var refreshToken = 0

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                CabsAdminView(refreshToken: refreshToken)

                newRequestMenu
                    .padding(.trailing, Theme.Spacing.lg)
                    .padding(.bottom, Theme.Spacing.lg)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.conveneBackground)
            .navigationTitle("Transport")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showRequestCab) {
                RequestCabSheet {
                    refreshToken += 1
                }
            }
            .sheet(isPresented: $showCreateCabTask) {
                CreateCabTaskSheet {
                    refreshToken += 1
                }
            }
        }
    }

    private var newRequestMenu: some View {
        Menu {
            Button {
                showRequestCab = true
            } label: {
                Label("Book a cab", systemImage: "person.fill.badge.plus")
            }

            Button {
                showCreateCabTask = true
            } label: {
                Label("Create & allot directly", systemImage: "car.badge.plus")
            }
        } label: {
            Label("New", systemImage: "plus")
                .font(.body.weight(.medium))
                .foregroundStyle(Color.conveneOnAccent)
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.vertical, Theme.Spacing.md)
                .background(Color.conveneAccent, in: Capsule())
                .shadow(
                    color: Theme.Shadow.buttonColor,
                    radius: Theme.Shadow.buttonRadius,
                    x: 0,
                    y: Theme.Shadow.buttonY
                )
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("New cab request")
        .accessibilityHint("Book a cab or create and allot one directly")
    }
}

#Preview {
    TransportView()
        .environment(AppState())
}
