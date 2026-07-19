//
//  PosterRowView.swift
//  convene
//
//  List row + status badge for the Posters tab.
//

import SwiftUI

struct PosterStatusBadge: View {
    let status: PosterStatus

    var body: some View {
        Label(status.displayName, systemImage: status.systemImage)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(status.tint)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xxs)
            .background(status.tint.opacity(0.12), in: Capsule())
            .accessibilityLabel("Status: \(status.displayName)")
    }
}

struct PosterRowView: View {
    let poster: Poster

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: poster.posterType.systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(poster.posterType.tint)
                .frame(width: 36, height: 36)
                .background(
                    poster.posterType.tint.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous)
                )
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(poster.title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Color.conveneTextPrimary)
                    .lineLimit(1)

                Text(poster.associationSummary)
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .lineLimit(1)

                HStack(spacing: Theme.Spacing.sm) {
                    Text(poster.posterType.displayName)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color.conveneTextTertiary)

                    Text("v\(poster.currentVersion)")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color.conveneTextTertiary)

                    if poster.isOverdue {
                        Label("Overdue", systemImage: "exclamationmark.circle.fill")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color.googleRed)
                    }
                }
            }

            Spacer(minLength: Theme.Spacing.sm)

            PosterStatusBadge(status: poster.status)
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilitySummary)
    }

    private var accessibilitySummary: String {
        var parts = [
            poster.title,
            poster.posterType.displayName,
            poster.associationSummary,
            "version \(poster.currentVersion)",
            "status \(poster.status.displayName)",
        ]
        if poster.isOverdue {
            parts.append("overdue")
        }
        return parts.joined(separator: ", ")
    }
}

#Preview("Rows") {
    List {
        ForEach(MockPosterSeed.posters.prefix(5)) { poster in
            PosterRowView(poster: poster)
        }
    }
    .listStyle(.insetGrouped)
}
