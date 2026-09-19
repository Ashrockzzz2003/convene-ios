//
//  TransportView.swift
//  convene
//
//  Transport tab — cab requests list with a toolbar "New" menu that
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
            CabsAdminView(
                refreshToken: refreshToken,
                onBookCab: { showRequestCab = true },
                onCreateAndAllot: { showCreateCabTask = true }
            )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.conveneBackground)
                .navigationTitle("Transport")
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
}

#Preview {
    let viewModel = CabsAdminViewModel()
    viewModel.tasks = MockTransportService.previewTasks()
    return NavigationStack {
        CabsAdminView(previewViewModel: viewModel)
            .navigationTitle("Transport")
    }
    .environment(AppState())
}
