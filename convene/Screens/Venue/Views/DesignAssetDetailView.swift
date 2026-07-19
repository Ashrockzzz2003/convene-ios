//
//  DesignAssetDetailView.swift
//  convene
//

import SwiftUI

struct DesignAssetDetailView: View {
    @Environment(AppState.self) private var appState

    let asset: DesignAsset
    let venueName: String

    var body: some View {
        List {
            Section("Asset") {
                LabeledContent("Venue", value: venueName)
                LabeledContent("Type", value: asset.posterType)
                LabeledContent("Review", value: asset.isApproved ? "Approved" : "In Review")
            }

            Section("Operations") {
                NavigationLink {
                    StatusTimelineEditorView(
                        target: .poster(asset.id),
                        title: "\(asset.title) Status",
                        service: appState.statusUpdateService
                    )
                } label: {
                    Label("Status updates", systemImage: "clock.arrow.circlepath")
                }
            }
        }
        .navigationTitle(asset.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
