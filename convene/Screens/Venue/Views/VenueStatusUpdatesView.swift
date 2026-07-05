//
//  VenueStatusUpdatesView.swift
//  convene
//

import SwiftUI

struct VenueStatusUpdatesView: View {
    let venueName: String
    let summary: String
    let latestUpdate: VenueStatusUpdate?

    var body: some View {
        List {
            Section("Current Summary") {
                Text(summary)
            }

            if let latestUpdate {
                Section("Latest Update") {
                    HStack {
                        Image(systemName: latestUpdate.category.systemImage)
                            .foregroundStyle(latestUpdate.category.tint)
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text(latestUpdate.message)
                            Text(latestUpdate.createdAt, style: .relative)
                                .font(.caption)
                                .foregroundStyle(Color.conveneTextSecondary)
                        }
                    }
                }
            }

            Section {
                Text("Full status timeline will load from the API.")
                    .font(.footnote)
                    .foregroundStyle(Color.conveneTextSecondary)
            }
        }
        .navigationTitle("Status Updates")
        .navigationBarTitleDisplayMode(.inline)
    }
}
