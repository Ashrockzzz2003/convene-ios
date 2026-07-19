//
//  PosterRowView.swift
//  convene
//
//  List row + status badge for the PR tab, styled after the Stay tab's
//  pool rows: title/badge header, metric columns, divider, activity footer.
//

import SwiftUI

struct PosterStatusBadge: View {
    let status: PosterStatus

    var body: some View {
        Text(status.displayName)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(status.tint)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xs)
            .background(status.tint.opacity(0.12), in: Capsule())
            .accessibilityLabel("Status: \(status.displayName)")
    }
}

struct PosterRowView: View {
    let poster: Poster

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(poster.title)
                        .font(.headline)
                        .foregroundStyle(Color.conveneTextPrimary)

                    Label(poster.associationSummary, systemImage: "mappin.and.ellipse")
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                        .lineLimit(1)
                }

                Spacer()

                PosterStatusBadge(status: poster.status)
            }

            HStack(spacing: Theme.Spacing.xl) {
                metric(title: "Type", value: poster.posterType.displayName)
                metric(title: "Version", value: "v\(poster.currentVersion)")
                metric(title: "Files", value: "\(poster.currentAttachments.count)")
            }

            if let designer = poster.assignedDesigner {
                Text("Designer · \(designer)")
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .lineLimit(1)
            }

            Divider()

            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "clock.arrow.circlepath")
                Text(dueSummary)
                    .lineLimit(1)
                Spacer()
                Text(poster.updatedAt, style: .relative)
            }
            .font(.caption)
            .foregroundStyle(poster.isOverdue ? Color.googleRed : Color.conveneTextTertiary)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilitySummary)
    }

    private func metric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(.caption)
                .foregroundStyle(Color.conveneTextTertiary)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.conveneTextPrimary)
                .lineLimit(1)
        }
    }

    private var dueSummary: String {
        if poster.isOverdue {
            "Overdue"
        } else if let dueDate = poster.dueDate, !poster.status.isTerminal {
            "Due \(dueDate.formatted(.relative(presentation: .named)))"
        } else {
            poster.status.displayName
        }
    }

    private var accessibilitySummary: String {
        var parts = [
            poster.title,
            poster.posterType.displayName,
            poster.associationSummary,
            "version \(poster.currentVersion)",
            "\(poster.currentAttachments.count) files",
            "status \(poster.status.displayName)",
        ]
        if let designer = poster.assignedDesigner {
            parts.append("designer \(designer)")
        }
        if poster.isOverdue {
            parts.append("overdue")
        } else if let dueDate = poster.dueDate, !poster.status.isTerminal {
            parts.append("due \(dueDate.formatted(.relative(presentation: .named)))")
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
