//
//  CabsAdminView.swift
//  convene
//
//  Admin workflow — transport staff allotment tasks, status filters,
//  and fleet assignment.
//

import SwiftUI

struct CabsAdminView: View {
    /// Parent bumps this after a sheet mutates data; the list reloads in
    /// place, keeping scroll position and the selected filter.
    var refreshToken = 0

    @Environment(AppState.self) private var appState
    @State private var viewModel = CabsAdminViewModel()
    @State private var taskToAssign: StaffAllotmentTask?

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.tasks.isEmpty {
                ProgressView("Loading requests…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.tasks.isEmpty {
                ContentUnavailableView {
                    Label("No Requests", systemImage: "car.fill")
                } description: {
                    Text("Incoming cab requests will appear here.")
                }
            } else {
                requestList
            }
        }
        .refreshable {
            await viewModel.load(using: appState.cabService)
        }
        .task {
            if viewModel.tasks.isEmpty {
                await viewModel.load(using: appState.cabService)
            }
        }
        .onChange(of: refreshToken) {
            Task { await viewModel.load(using: appState.cabService) }
        }
        .sheet(item: $taskToAssign) { task in
            AssignCabSheet(task: task) { assignment in
                await viewModel.assign(
                    taskId: task.id,
                    assignment: assignment,
                    using: appState.cabService
                )
            }
        }
    }

    private var requestList: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.md) {
                filterChips

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(Color.googleRed)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if viewModel.filteredTasks.isEmpty {
                    emptyFilterState
                } else {
                    ForEach(viewModel.filteredTasks) { task in
                        NavigationLink {
                            TransportDetailView(taskId: task.id) {
                                await viewModel.load(using: appState.cabService)
                            }
                        } label: {
                            CabTaskCard(task: task) {
                                taskToAssign = task
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Opens request details")
                    }
                }
            }
            .padding(Theme.Spacing.lg)
            // Keeps the last card clear of the floating "New" button.
            .padding(.bottom, Theme.Spacing.xxxl + Theme.Spacing.xl)
        }
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                filterChip(nil, label: "All")

                ForEach(TransportRequestStatus.allCases) { status in
                    filterChip(status, label: status.displayName)
                }
            }
        }
        .scrollClipDisabled()
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Filter requests by status")
    }

    private func filterChip(_ status: TransportRequestStatus?, label: String) -> some View {
        let isSelected = viewModel.statusFilter == status
        let count = viewModel.count(for: status)

        return Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                viewModel.statusFilter = status
            }
        } label: {
            HStack(spacing: Theme.Spacing.xs) {
                if let status {
                    Circle()
                        .fill(status.tint)
                        .frame(width: 7, height: 7)
                        .accessibilityHidden(true)
                }
                Text(label)
                Text("\(count)")
                    .foregroundStyle(isSelected ? Color.conveneOnAccent.opacity(0.85) : Color.conveneTextTertiary)
            }
            .font(.subheadline.weight(isSelected ? .semibold : .regular))
            .foregroundStyle(isSelected ? Color.conveneOnAccent : Color.conveneTextPrimary)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(
                isSelected ? Color.conveneAccent : Color.conveneSurface,
                in: Capsule()
            )
            .overlay {
                if !isSelected {
                    Capsule().strokeBorder(Color.conveneFieldBorder, lineWidth: 1)
                }
            }
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("\(label), \(count) requests")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private var emptyFilterState: some View {
        ContentUnavailableView {
            Label(
                "No \(viewModel.statusFilter?.displayName.lowercased() ?? "") requests",
                systemImage: viewModel.statusFilter?.systemImage ?? "car.fill"
            )
        } description: {
            Text("Requests with this status will appear here.")
        }
        .padding(.top, Theme.Spacing.xl)
    }
}

// MARK: - Card

private struct CabTaskCard: View {
    let task: StaffAllotmentTask
    let onAssign: () -> Void

    private var status: TransportRequestStatus { task.transportStatus }

    private var pickupIcon: String {
        task.selfServeMeta?.pickupLocation.systemImage
            ?? task.fleetMeta?.pickupLocation.systemImage
            ?? "location.fill"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top, spacing: Theme.Spacing.md) {
                Image(systemName: status.systemImage)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(status.tint)
                    .frame(width: 40, height: 40)
                    .background(status.tint.opacity(0.12), in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(task.title)
                        .font(.headline)
                        .foregroundStyle(Color.conveneTextPrimary)
                        .lineLimit(1)

                    if let start = task.startTime {
                        Text("\(start.formatted(date: .abbreviated, time: .shortened)) · \(start.formatted(.relative(presentation: .named)))")
                            .font(.caption)
                            .foregroundStyle(pickupTimeIsPast ? Color.googleYellow : Color.conveneTextTertiary)
                    }
                }

                Spacer(minLength: Theme.Spacing.sm)

                Text(status.displayName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(status.tint)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(status.tint.opacity(0.12), in: Capsule())
                    .accessibilityLabel("Status: \(status.displayName)")
            }

            HStack(spacing: Theme.Spacing.lg) {
                Label(TransportMeta.pickupLabel(for: task), systemImage: pickupIcon)
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .lineLimit(1)

                if let mapsUrl = task.selfServeMeta?.mapsUrl ?? task.fleetMeta?.mapsUrl, !mapsUrl.isEmpty {
                    Label("Pin", systemImage: "link")
                        .font(.caption)
                        .foregroundStyle(Color.conveneAccent)
                }
            }

            if let notes = task.selfServeMeta?.notes ?? task.desc, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .lineLimit(2)
            }

            footer
        }
        .padding(Theme.Spacing.lg)
        .conveneCardSurface()
    }

    private var pickupTimeIsPast: Bool {
        guard status.isActive, let start = task.startTime else { return false }
        return start < .now
    }

    @ViewBuilder private var footer: some View {
        if status == .new {
            HStack {
                Spacer()
                Button(action: onAssign) {
                    Label("Assign cab", systemImage: "steeringwheel")
                        .font(.subheadline.weight(.medium))
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .tint(Color.conveneAccent)
                .accessibilityHint("Records the fleet vehicle for this request")
            }
        } else if let fleet = task.fleetMeta, TransportMeta.isFleetRecorded(in: fleet) {
            HStack(spacing: Theme.Spacing.md) {
                Label(fleet.driverName, systemImage: "person.fill")
                Label(fleet.regNo, systemImage: "car.fill")
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(Color.conveneTextSecondary)
            .lineLimit(1)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.conveneBackground, in: RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Driver \(fleet.driverName), vehicle \(fleet.regNo)")
        }
    }
}

#Preview {
    NavigationStack {
        CabsAdminView()
    }
    .environment(AppState())
}
