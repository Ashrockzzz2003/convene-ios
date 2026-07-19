//
//  ReviewComponents.swift
//  convene
//
//  Shared review-workflow UI used by PR (posters) and Finance
//  (procurements): a step progress rail, comment rows with initials
//  avatars, and connected timeline rows.
//

import SwiftUI

// MARK: - Progress rail

/// Horizontal step rail (e.g. Draft → In Review → Approved).
/// A rejected workflow tints the current step red instead of advancing;
/// a cancelled workflow dims the whole rail.
struct ReviewProgressRail: View {
    let steps: [String]
    /// Index of the current step; pass -1 for cancelled/none.
    let currentIndex: Int
    var isRejected = false
    var isCancelled = false
    let accessibilityLabel: String

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                let isReached = index <= currentIndex
                let tint = stepTint(index: index, isReached: isReached)

                VStack(spacing: Theme.Spacing.xxs) {
                    Capsule()
                        .fill(isReached ? tint : Color.conveneFieldBorder)
                        .frame(height: 4)
                    Text(step)
                        .font(.caption2.weight(index == currentIndex ? .semibold : .regular))
                        .foregroundStyle(isReached ? tint : Color.conveneTextTertiary)
                }
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
    }

    private func stepTint(index: Int, isReached: Bool) -> Color {
        if isRejected && index == currentIndex {
            .googleRed
        } else if isCancelled {
            Color.conveneTextTertiary
        } else if isReached {
            currentIndex == steps.count - 1 ? .googleGreen : Color.conveneAccent
        } else {
            Color.conveneFieldBorder
        }
    }
}

// MARK: - Comments

/// Comment row with an initials avatar, author line, optional badge
/// (e.g. "v2"), relative timestamp, and message body.
struct ReviewCommentRow: View {
    let authorName: String
    var badge: String?
    let message: String
    let date: Date

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            ReviewAuthorAvatar(name: authorName)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack(spacing: Theme.Spacing.sm) {
                    Text(authorName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.conveneTextPrimary)

                    if let badge {
                        Text(badge)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color.conveneAccent)
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.vertical, 1)
                            .background(Color.conveneAccent.opacity(0.12), in: Capsule())
                    }

                    Spacer()

                    Text(date, format: .relative(presentation: .named))
                        .font(.caption2)
                        .foregroundStyle(Color.conveneTextTertiary)
                }

                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextSecondary)
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(authorName): \(message)")
    }
}

/// Circular initials avatar used next to comments.
struct ReviewAuthorAvatar: View {
    let name: String

    var body: some View {
        Text(initials)
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color.conveneAccent)
            .frame(width: 30, height: 30)
            .background(Color.conveneAccent.opacity(0.12), in: Circle())
            .accessibilityHidden(true)
    }

    private var initials: String {
        let parts = name.split(separator: " ").prefix(2)
        let letters = parts.compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }
}

// MARK: - Timeline

/// Connected-rail timeline row: an icon bubble joined to the next row by
/// a vertical line, with a message, optional detail, and a footnote.
struct ReviewTimelineRow: View {
    let systemImage: String
    let tint: Color
    let message: String
    var detail: String?
    let footnote: String
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            VStack(spacing: 0) {
                Image(systemName: systemImage)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tint)
                    .frame(width: 26, height: 26)
                    .background(tint.opacity(0.12), in: Circle())

                if !isLast {
                    Rectangle()
                        .fill(Color.conveneFieldBorder)
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                        .padding(.vertical, Theme.Spacing.xxs)
                }
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextPrimary)

                if let detail {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                }

                Text(footnote)
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextTertiary)
            }
            .padding(.bottom, isLast ? 0 : Theme.Spacing.sm)
        }
        .listRowSeparator(.hidden)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(message). \(footnote)")
    }
}

#Preview("Review components") {
    List {
        Section {
            ReviewProgressRail(
                steps: ["Draft", "In Review", "Approved"],
                currentIndex: 1,
                accessibilityLabel: "Review progress: In Review"
            )
        }
        Section("Comments") {
            ReviewCommentRow(
                authorName: "Meera S.",
                badge: "v2",
                message: "Please brighten the headline color.",
                date: .now.addingTimeInterval(-3_600)
            )
        }
        Section("Timeline") {
            ReviewTimelineRow(
                systemImage: "paperplane.fill",
                tint: .conveneAccent,
                message: "Submitted for review",
                footnote: "Meera S. · 2 hours ago",
                isLast: false
            )
            ReviewTimelineRow(
                systemImage: "checkmark.seal.fill",
                tint: .googleGreen,
                message: "Approved",
                footnote: "Ops desk · 1 hour ago",
                isLast: true
            )
        }
    }
    .listStyle(.insetGrouped)
}
