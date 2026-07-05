//
//  DesignAssetDetailView.swift
//  convene
//

import SwiftUI

struct DesignAssetDetailView: View {
    let asset: DesignAsset
    let venueName: String

    var body: some View {
        List {
            Section("Asset") {
                LabeledContent("Venue", value: venueName)
                LabeledContent("Type", value: asset.posterType)
                LabeledContent("Review", value: asset.isApproved ? "Approved" : "In Review")
            }
        }
        .navigationTitle(asset.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
