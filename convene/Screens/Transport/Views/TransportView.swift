//
//  TransportView.swift
//  convene
//
//  Transport tab — cabs list with a FAB to book via bottom sheet.
//

import SwiftUI

struct TransportView: View {
    @State private var showRequestCab = false
    @State private var cabsListRefreshID = UUID()

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                CabsAdminView()
                    .id(cabsListRefreshID)

                bookButton
                    .padding(.trailing, Theme.Spacing.lg)
                    .padding(.bottom, Theme.Spacing.lg)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.conveneBackground)
            .navigationTitle("Transport")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showRequestCab) {
                RequestCabSheet {
                    cabsListRefreshID = UUID()
                }
            }
        }
    }

    private var bookButton: some View {
        Button {
            showRequestCab = true
        } label: {
            Label("Book", systemImage: "plus")
                .font(.body.weight(.medium))
                .foregroundStyle(Color.conveneOnAccent)
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.vertical, Theme.Spacing.md)
                .background(Color.conveneAccent, in: Capsule())
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("Book a cab")
    }
}

#Preview {
    TransportView()
        .environment(AppState())
}
