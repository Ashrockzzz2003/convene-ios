//
//  VenueCard.swift
//  convene
//
//  Compact venue card for horizontal hub lists — vertical badge, name,
//  latest status, and a count summary.
//

import SwiftUI

struct VenueCard: View {
    let venue: Venue

    private var vertical: Vertical { venue.vertical }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            header
            Text(venue.name)
                .font(.headline)
                .foregroundStyle(Color.conveneTextPrimary)
                .lineLimit(2)

            if let description = venue.description, !description.isEmpty {
                Text(description)
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .lineLimit(2)
            }

            if let status = venue.latestStatusUpdate {
                statusRow(status)
            }

            countBadges
        }
        .padding(Theme.Spacing.lg)
        .frame(width: Theme.Size.venueCardWidth, alignment: .leading)
        .background(Color.conveneSurface, in: cardShape)
        .overlay { cardShape.strokeBorder(Color.conveneFieldBorder, lineWidth: 1) }
    }

    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous)
    }

    private var header: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: vertical.systemImage)
                .font(.caption.weight(.semibold))
                .foregroundStyle(vertical.tint)
                .frame(width: 28, height: 28)
                .background(vertical.tint.opacity(0.15), in: Circle())

            Text(vertical.displayName)
                .font(.caption.weight(.semibold))
                .foregroundStyle(vertical.tint)

            Spacer(minLength: 0)
        }
    }

    private func statusRow(_ status: VenueStatusUpdate) -> some View {
        let tint = status.category == .general ? vertical.tint : status.category.tint

        return HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Circle()
                .fill(tint)
                .frame(width: 7, height: 7)
                .padding(.top, 5)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(status.message)
                    .font(.footnote)
                    .foregroundStyle(Color.conveneTextPrimary)
                    .lineLimit(2)

                Text(status.createdAt, style: .relative)
                    .font(.caption2)
                    .foregroundStyle(Color.conveneTextTertiary)
            }
        }
        .padding(Theme.Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            tint.opacity(0.08),
            in: RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous)
        )
    }

    private var countBadges: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            countPill(
                venue.countSummary,
                systemImage: vertical.systemImage,
                tint: vertical.tint
            )

            if venue.financeItemCount > 0 {
                countPill(
                    venue.financeCountSummary,
                    systemImage: Vertical.finance.systemImage,
                    tint: Vertical.finance.tint
                )
            }

            if venue.designItemCount > 0 {
                countPill(
                    venue.designCountSummary,
                    systemImage: Vertical.design.systemImage,
                    tint: Vertical.design.tint
                )
            }
        }
    }

    private func countPill(_ text: String, systemImage: String, tint: Color) -> some View {
        Label(text, systemImage: systemImage)
            .font(.caption.weight(.medium))
            .foregroundStyle(tint)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xs)
            .background(tint.opacity(0.12), in: Capsule())
    }
}

#Preview {
    ScrollView(.horizontal) {
        HStack(spacing: Theme.Spacing.md) {
            VenueCard(venue: Venue(
                name: "Main Auditorium",
                description: "Primary hall for keynotes and plenary sessions.",
                venueType: .hall,
                latestStatusUpdate: VenueStatusUpdate(
                    venueId: UUID(),
                    message: "Sound check complete — ready for opening keynote."
                ),
                itemCount: 14,
                financeItemCount: 9,
                designItemCount: 11
            ))
            VenueCard(venue: Venue(
                name: "Food Court A",
                description: "Multi-cuisine stalls and beverage counters.",
                venueType: .food,
                latestStatusUpdate: VenueStatusUpdate(
                    venueId: UUID(),
                    message: "Lunch service started."
                ),
                itemCount: 22
            ))
        }
        .padding()
    }
}
