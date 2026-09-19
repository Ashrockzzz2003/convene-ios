//
//  CabsAdminView.swift
//  convene
//
//  Admin workflow — transport staff allotment tasks, status filter,
//  and fleet assignment. Styled after the Stay tab: inset-grouped list,
//  metric columns, divider + activity footer, toolbar filter menu.
//

import SwiftUI

struct CabsAdminView: View {
    /// Parent bumps this after a sheet mutates data; the list reloads in
    /// place, keeping scroll position and the selected filter.
    var refreshToken = 0
    var onBookCab: () -> Void = {}
    var onCreateAndAllot: () -> Void = {}

    @Environment(AppState.self) private var appState
    @State private var viewModel: CabsAdminViewModel
    @State private var taskToAssign: StaffAllotmentTask?

    init(
        refreshToken: Int = 0,
        onBookCab: @escaping () -> Void = {},
        onCreateAndAllot: @escaping () -> Void = {}
    ) {
        self.refreshToken = refreshToken
        self.onBookCab = onBookCab
        self.onCreateAndAllot = onCreateAndAllot
        _viewModel = State(initialValue: CabsAdminViewModel())
    }

    /// Synchronous preview entry — skips async loading entirely.
    init(previewViewModel: CabsAdminViewModel) {
        _viewModel = State(initialValue: previewViewModel)
    }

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
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                filterMenu
                newRequestMenu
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

    // MARK: - List

    private var requestList: some View {
        List {
            if let error = viewModel.errorMessage {
                Section {
                    Label(error, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.googleRed)
                }
            }

            Section {
                if viewModel.filteredTasks.isEmpty {
                    emptyFilterState
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(viewModel.filteredTasks) { task in
                        NavigationLink {
                            TransportDetailView(taskId: task.id) {
                                await viewModel.load(using: appState.cabService)
                            }
                        } label: {
                            CabTaskRow(task: task) {
                                taskToAssign = task
                            }
                        }
                        .accessibilityHint("Opens request details")
                    }
                }
            } header: {
                HStack {
                    Text(viewModel.statusFilter?.displayName ?? "Requests")
                    Spacer()
                    Text("\(viewModel.filteredTasks.count)")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .animation(.default, value: viewModel.filteredTasks)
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
    }

    // MARK: - Filter

    private var newRequestMenu: some View {
        Menu {
            Button(action: onBookCab) {
                Label("Book a cab", systemImage: "person.fill.badge.plus")
            }
            Button(action: onCreateAndAllot) {
                Label("Create & allot directly", systemImage: "car.badge.plus")
            }
        } label: {
            Image(systemName: "plus")
        }
        .accessibilityLabel("New cab request")
        .accessibilityHint("Book a cab or create and allot one directly")
    }

    private var filterMenu: some View {
        Menu {
            Button("All statuses") { viewModel.statusFilter = nil }
            Divider()
            ForEach(TransportRequestStatus.allCases) { status in
                Button {
                    viewModel.statusFilter = status
                } label: {
                    if viewModel.statusFilter == status {
                        Label(status.displayName, systemImage: "checkmark")
                    } else {
                        Text(status.displayName)
                    }
                }
            }
        } label: {
            Image(
                systemName: viewModel.statusFilter == nil
                    ? "line.3.horizontal.decrease"
                    : "line.3.horizontal.decrease.circle.fill"
            )
        }
        .accessibilityLabel("Filter requests")
    }
}

// MARK: - Row

private struct CabTaskRow: View {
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
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(task.title)
                        .font(.headline)
                        .foregroundStyle(Color.conveneTextPrimary)

                    Label(TransportMeta.pickupLabel(for: task), systemImage: pickupIcon)
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                        .lineLimit(1)
                }

                Spacer()

                TransportStatusBadge(status: status)
            }

            HStack(spacing: Theme.Spacing.xl) {
                if let start = task.startTime {
                    TransportMetric(
                        title: "Pickup",
                        value: start.formatted(date: .abbreviated, time: .shortened)
                    )
                }

                if let fleet = task.fleetMeta, TransportMeta.isFleetRecorded(in: fleet) {
                    TransportMetric(title: "Driver", value: fleet.driverName)
                    TransportMetric(title: "Vehicle", value: fleet.regNo)
                }
            }

            if let notes = task.selfServeMeta?.notes ?? task.desc, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .lineLimit(1)
            }

            Divider()

            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "clock.arrow.circlepath")
                Text(activitySummary)
                    .lineLimit(1)

                Spacer()

                if status == .new {
                    Button("Assign cab", action: onAssign)
                        .font(.caption.weight(.semibold))
                        .buttonStyle(.borderless)
                        .tint(Color.conveneAccent)
                        .accessibilityHint("Records the fleet vehicle for this request")
                }
            }
            .font(.caption)
            .foregroundStyle(pickupTimeIsPast ? Color.googleYellow : Color.conveneTextTertiary)
        }
        .padding(.vertical, Theme.Spacing.sm)
    }

    private var pickupTimeIsPast: Bool {
        guard status.isActive, let start = task.startTime else { return false }
        return start < .now
    }

    private var activitySummary: String {
        guard let start = task.startTime else { return status.displayName }
        return status.isActive
            ? "Pickup \(start.formatted(.relative(presentation: .named)))"
            : status.displayName
    }
}

struct TransportStatusBadge: View {
    let status: TransportRequestStatus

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

struct TransportMetric: View {
    let title: String
    let value: String

    var body: some View {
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
}

#Preview {
    let viewModel = CabsAdminViewModel()
    viewModel.tasks = MockTransportService.previewTasks()
    return NavigationStack {
        CabsAdminView(previewViewModel: viewModel)
    }
    .environment(AppState())
}
