//
//  DrillDownRow.swift
//  convene
//
//  Standard chevron row for drill-down lists inside a venue.
//

import SwiftUI

struct DrillDownRow: View {
    let title: String
    var subtitle: String?
    var systemImage: String?
    var tint: Color = Color.conveneAccent
    var detail: String?
    var trailingBadge: String?
    var trailingBadgeTint: Color = Color.conveneTextSecondary

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(tint)
                    .frame(width: 32, height: 32)
                    .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous))
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Color.conveneTextPrimary)
                    .lineLimit(1)

                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: Theme.Spacing.sm)

            if let trailingBadge {
                Text(trailingBadge)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(trailingBadgeTint)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(trailingBadgeTint.opacity(0.12), in: Capsule())
            }

            if let detail {
                Text(detail)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.conveneTextSecondary)
            }

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.conveneTextTertiary)
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.md)
        .contentShape(Rectangle())
    }
}

#Preview {
    VStack(spacing: 0) {
        DrillDownRow(
            title: "Opening Keynote",
            subtitle: "3 speakers · Sound check complete",
            systemImage: "calendar",
            detail: "10:00 AM"
        )
        Divider()
        DrillDownRow(
            title: "Stage Crew",
            subtitle: "Ravi K.",
            systemImage: "person.fill",
            trailingBadge: "Ongoing",
            trailingBadgeTint: .conveneAccent
        )
    }
}
