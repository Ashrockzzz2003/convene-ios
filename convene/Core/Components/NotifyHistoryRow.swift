//
//  NotifyHistoryRow.swift
//  convene
//
//  Shared sent-notification row used by every Notify surface (venue,
//  event, transport) so history reads the same across the app.
//

import SwiftUI

struct NotifyHistoryRow: View {
    let title: String
    let message: String
    let sentAt: Date
    let sentBy: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color.conveneTextPrimary)

                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .lineLimit(3)
            }

            Divider()

            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "paperplane")
                Text("Sent by \(sentBy)")
                    .lineLimit(1)
                Spacer()
                Text(sentAt, style: .relative)
            }
            .font(.caption)
            .foregroundStyle(Color.conveneTextTertiary)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(title). \(message). Sent by \(sentBy), \(sentAt.formatted(date: .abbreviated, time: .shortened))"
        )
    }
}

#Preview {
    List {
        NotifyHistoryRow(
            title: "Sound check moved",
            message: "Sound check for the opening act is now at 4 PM sharp.",
            sentAt: .now.addingTimeInterval(-3_600),
            sentBy: "Ops desk"
        )
    }
    .listStyle(.insetGrouped)
}
