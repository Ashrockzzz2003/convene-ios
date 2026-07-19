//
//  VenueDetailView.swift
//  convene
//
//  Top-layer drill-down for a venue — status, stats, and navigable sections
//  into events, staff, procurements, and design assets.
//

import SwiftUI

struct VenueDetailView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel: VenueDetailViewModel

    init(venueId: UUID) {
        _viewModel = State(initialValue: VenueDetailViewModel(venueId: venueId))
    }

    /// Synchronous preview entry — skips async loading entirely.
    init(previewDetail: VenueDetail) {
        let viewModel = VenueDetailViewModel(venueId: previewDetail.venue.id)
        viewModel.detail = previewDetail
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            if let detail = viewModel.detail {
                detailContent(detail)
            } else if viewModel.isLoading {
                ProgressView("Loading venue…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ContentUnavailableView {
                    Label("Venue Unavailable", systemImage: "building.2")
                } description: {
                    Text(viewModel.errorMessage ?? "Something went wrong.")
                }
            }
        }
        .background(Color.conveneBackground)
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(viewModel.detail?.venue.name ?? "Venue")
        .refreshable {
            await reload()
        }
        .task {
            await loadIfNeeded()
        }
    }

    private func loadIfNeeded() async {
        guard viewModel.detail == nil else { return }
        await reload()
    }

    private func reload() async {
        await viewModel.load(using: appState.venueService)
    }

    @ViewBuilder
    private func detailContent(_ detail: VenueDetail) -> some View {
        let venue = detail.venue
        let vertical = venue.vertical

        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxl) {
                headerBlock(venue: venue, vertical: vertical)
                statusBlock(detail: detail, vertical: vertical)
                statsBlock(detail: detail, vertical: vertical)
                operationsBlock(detail: detail)

                if detail.showsPrimarySection {
                    sectionCard {
                        VenueSectionHeader(detail.primarySectionTitle, count: detail.events.count, systemImage: "calendar")
                        ForEach(Array(detail.events.enumerated()), id: \.element.id) { index, event in
                            if index > 0 { sectionDivider }
                            NavigationLink {
                                EventDetailView(event: event, venueName: venue.name)
                            } label: {
                                DrillDownRow(
                                    title: event.name,
                                    subtitle: eventSubtitle(event),
                                    systemImage: "calendar",
                                    tint: vertical.tint,
                                    detail: eventTimeLabel(event)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                if !detail.staffAllotments.isEmpty {
                    sectionCard {
                        VenueSectionHeader(
                            "Staff Allotments",
                            count: detail.staffAllotmentCount,
                            systemImage: "person.2.fill"
                        )
                        NavigationLink {
                            StaffAssignmentsView(
                                target: .venue(venue.id),
                                title: "\(venue.name) Staff",
                                service: appState.staffService
                            )
                        } label: {
                            DrillDownRow(
                                title: "Manage assignments",
                                subtitle: "Add, edit or remove venue staff",
                                systemImage: "person.badge.plus",
                                tint: Color.conveneAccent
                            )
                        }
                        .buttonStyle(.plain)
                        sectionDivider
                        ForEach(Array(detail.staffAllotments.enumerated()), id: \.element.id) { index, allotment in
                            if index > 0 { sectionDivider }
                            NavigationLink {
                                StaffAllotmentDetailView(allotment: allotment, venueName: venue.name)
                            } label: {
                                DrillDownRow(
                                    title: allotment.title,
                                    subtitle: allotment.assigneeName ?? allotment.description,
                                    systemImage: allotment.type.systemImage,
                                    tint: allotment.type.tint,
                                    trailingBadge: allotment.status.displayName,
                                    trailingBadgeTint: allotment.status.tint
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                if !detail.procurements.isEmpty {
                    sectionCard {
                        VenueSectionHeader(
                            "Procurements",
                            count: detail.procurementCount,
                            systemImage: "indianrupeesign.circle"
                        )
                        ForEach(Array(detail.procurements.enumerated()), id: \.element.id) { index, item in
                            if index > 0 { sectionDivider }
                            NavigationLink {
                                ProcurementDetailView(item: item, venueName: venue.name)
                            } label: {
                                DrillDownRow(
                                    title: item.title,
                                    subtitle: item.type.displayName,
                                    systemImage: Vertical.finance.systemImage,
                                    tint: Vertical.finance.tint,
                                    detail: item.formattedAmount,
                                    trailingBadge: item.isApproved ? "Approved" : "Pending",
                                    trailingBadgeTint: item.isApproved ? .green : .orange
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                if !detail.designAssets.isEmpty {
                    sectionCard {
                        VenueSectionHeader(
                            "Design Assets",
                            count: detail.designAssets.count,
                            systemImage: Vertical.design.systemImage
                        )
                        ForEach(Array(detail.designAssets.enumerated()), id: \.element.id) { index, asset in
                            if index > 0 { sectionDivider }
                            NavigationLink {
                                DesignAssetDetailView(asset: asset, venueName: venue.name)
                            } label: {
                                DrillDownRow(
                                    title: asset.title,
                                    subtitle: asset.posterType,
                                    systemImage: Vertical.design.systemImage,
                                    tint: Vertical.design.tint,
                                    trailingBadge: asset.isApproved ? "Approved" : "In Review",
                                    trailingBadgeTint: asset.isApproved ? .green : .orange
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                sectionCard {
                    NavigationLink(value: HubRoute.venueTimeline(venue.id, venue.name)) {
                        DrillDownRow(
                            title: "Status Timeline",
                            subtitle: detail.statusUpdatesSummary,
                            systemImage: "text.bubble.fill",
                            tint: vertical.tint
                        )
                    }
                    .buttonStyle(.plain)
                    sectionDivider
                    NavigationLink(value: HubRoute.notify(.venue(venue.id, venue.name))) {
                        DrillDownRow(
                            title: "Notify Venue Team",
                            subtitle: "Compose an update and view sent history",
                            systemImage: "paperplane.fill",
                            tint: Color.conveneAccent
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, Theme.Spacing.lg)
        }
    }

    // MARK: - Blocks

    private func headerBlock(venue: Venue, vertical: Vertical) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: vertical.systemImage)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(vertical.tint)
                    .frame(width: 36, height: 36)
                    .background(vertical.tint.opacity(0.15), in: Circle())

                Text(vertical.displayName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(vertical.tint)
            }

            Text(venue.name)
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.conveneTextPrimary)

            if let description = venue.description, !description.isEmpty {
                Text(description)
                    .font(.body)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
    }

    private func statusBlock(detail: VenueDetail, vertical: Vertical) -> some View {
        let category = detail.venue.latestStatusUpdate?.category ?? .general
        let tint = category == .general ? vertical.tint : category.tint

        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: category.systemImage)
                    .foregroundStyle(tint)
                Text(category.displayName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tint)
                Spacer()
                if let update = detail.venue.latestStatusUpdate {
                    Text(update.createdAt, style: .relative)
                        .font(.caption2)
                        .foregroundStyle(Color.conveneTextTertiary)
                }
            }

            Text(detail.statusUpdatesSummary)
                .font(.body.weight(.medium))
                .foregroundStyle(Color.conveneTextPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint.opacity(0.10), in: RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.lg, style: .continuous)
                .strokeBorder(tint.opacity(0.25), lineWidth: 1)
        }
        .padding(.horizontal, Theme.Spacing.lg)
    }

    private func statsBlock(detail: VenueDetail, vertical: Vertical) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                statChip(detail.venue.countSummary, icon: vertical.systemImage, tint: vertical.tint)
                statChip("\(detail.staffAllotmentCount) Staff", icon: "person.2.fill", tint: Color.conveneAccent)
                statChip("\(detail.procurementCount) Procurements", icon: "doc.text.fill", tint: Vertical.finance.tint)
                if detail.venue.financeItemCount > 0 {
                    statChip(detail.venue.financeCountSummary, icon: Vertical.finance.systemImage, tint: Vertical.finance.tint)
                }
                if detail.venue.designItemCount > 0 {
                    statChip(detail.venue.designCountSummary, icon: Vertical.design.systemImage, tint: Vertical.design.tint)
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }

    private func operationsBlock(detail: VenueDetail) -> some View {
        let operations = MockHubOperations.venue(detail)
        return sectionCard {
            VenueSectionHeader("Operational Overview", systemImage: "chart.bar.fill")
            if let sponsor = operations.sponsor {
                LabeledContent("Sponsor", value: sponsor).padding(.horizontal, Theme.Spacing.lg)
            }
            if let serving = operations.foodServing {
                LabeledContent("Food service", value: serving).padding(.horizontal, Theme.Spacing.lg)
            }
            if !operations.menu.isEmpty {
                LabeledContent("Menu", value: operations.menu.joined(separator: ", "))
                    .padding(.horizontal, Theme.Spacing.lg)
            }
            LabeledContent(
                "Staff categories",
                value: operations.staffCounts.sorted { $0.key < $1.key }.map { "\($0.key) \($0.value)" }.joined(separator: " · ")
            )
            .padding(.horizontal, Theme.Spacing.lg)
            LabeledContent("Finance", value: "\(currency(operations.finance.spentPaise)) spent · \(currency(operations.finance.pendingPaise)) pending")
                .padding(.horizontal, Theme.Spacing.lg)
            if let latest = operations.timeline.first {
                LabeledContent(latest.source.rawValue, value: latest.message)
                    .padding(.horizontal, Theme.Spacing.lg)
            }
        }
    }

    private func currency(_ paise: Int) -> String {
        (Double(paise) / 100).formatted(.currency(code: "INR").precision(.fractionLength(0)))
    }

    private func statChip(_ text: String, icon: String, tint: Color) -> some View {
        Label(text, systemImage: icon)
            .font(.caption.weight(.medium))
            .foregroundStyle(tint)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(tint.opacity(0.12), in: Capsule())
    }

    private var sectionDivider: some View {
        Divider().padding(.leading, Theme.Spacing.lg)
    }

    private func sectionCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            content()
        }
        .padding(.vertical, Theme.Spacing.sm)
        .conveneCardSurface(cornerRadius: Theme.Radius.lg)
        .padding(.horizontal, Theme.Spacing.lg)
    }

    // MARK: - Formatting

    private func eventSubtitle(_ event: VenueEvent) -> String? {
        var parts: [String] = []
        if event.speakerCount > 0 {
            parts.append("\(event.speakerCount) speaker\(event.speakerCount == 1 ? "" : "s")")
        }
        if event.statusSummary != "No status update yet" {
            parts.append(event.statusSummary)
        }
        return parts.isEmpty ? event.description : parts.joined(separator: " · ")
    }

    private func eventTimeLabel(_ event: VenueEvent) -> String? {
        guard let start = event.startTime else { return nil }
        return start.formatted(date: .omitted, time: .shortened)
    }
}

#if DEBUG
#Preview("Main Auditorium") {
    if let detail = MockVenueCatalog.detail(for: MockVenueCatalog.hallId) {
        VenueDetailView.preview(detail)
    }
}
#endif
