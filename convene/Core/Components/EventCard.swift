//
//  EventCard.swift
//  convene
//
//  Compact event card for horizontal Hub lists.
//

import SwiftUI

struct EventCard: View {
    let item: HubEventItem

    private var event: VenueEvent { item.event }
    private var tint: Color { Vertical.hall.tint }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            header
            Text(event.name)
                .font(.headline)
                .foregroundStyle(Color.conveneTextPrimary)
                .lineLimit(2)

            Label(item.venueName, systemImage: "building.2")
                .font(.caption)
                .foregroundStyle(Color.conveneTextSecondary)
                .lineLimit(1)

            if let timeLabel = timeLabel {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "clock")
                        .font(.caption.weight(.semibold))
                    Text(timeLabel)
                        .font(.footnote.weight(.medium))
                }
                .foregroundStyle(tint)
                .padding(Theme.Spacing.sm)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(tint.opacity(0.08), in: RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous))
            }

            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .lineLimit(2)
            }

            if event.speakerCount > 0 {
                Label(
                    "\(event.speakerCount) speaker\(event.speakerCount == 1 ? "" : "s")",
                    systemImage: "person.2.fill"
                )
                .font(.caption.weight(.medium))
                .foregroundStyle(tint)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xs)
                .background(tint.opacity(0.12), in: Capsule())
            }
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
            Image(systemName: "calendar")
                .font(.caption.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 28, height: 28)
                .background(tint.opacity(0.15), in: Circle())

            Text("Event")
                .font(.caption.weight(.semibold))
                .foregroundStyle(tint)

            Spacer(minLength: 0)
        }
    }

    private var timeLabel: String? {
        guard let start = event.startTime else { return nil }
        let time = start.formatted(date: .omitted, time: .shortened)
        if Calendar.current.isDateInToday(start) {
            return "Today · \(time)"
        }
        if Calendar.current.isDateInTomorrow(start) {
            return "Tomorrow · \(time)"
        }
        return start.formatted(date: .abbreviated, time: .shortened)
    }

    private var subtitle: String? {
        guard event.statusSummary != "No status update yet" else {
            return event.description
        }
        return event.statusSummary
    }
}

#Preview {
    ScrollView(.horizontal) {
        HStack(spacing: Theme.Spacing.md) {
            if let detail = MockVenueCatalog.detail(for: MockVenueCatalog.hallId),
               let event = detail.events.first {
                EventCard(item: HubEventItem(event: event, venueName: detail.venue.name))
            }
        }
        .padding()
    }
}
