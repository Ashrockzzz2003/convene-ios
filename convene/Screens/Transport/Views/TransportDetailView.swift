//
//  TransportDetailView.swift
//  convene
//
//  Full detail for a transport task — trip info, fleet details,
//  lifecycle actions (assign / complete / cancel), and notifications.
//

import SwiftUI

struct TransportDetailView: View {
    let taskId: UUID
    /// Called after any successful mutation so the parent list can refresh.
    var onMutated: () async -> Void = {}

    @Environment(AppState.self) private var appState
    @State private var viewModel = TransportDetailViewModel()
    @State private var showAssignSheet = false
    @State private var showNotifySheet = false
    @State private var showCancelDialog = false
    @State private var cancelReason = ""

    var body: some View {
        Group {
            if let task = viewModel.task {
                content(for: task)
            } else if viewModel.isLoading {
                ProgressView("Loading request…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ContentUnavailableView {
                    Label("Request Unavailable", systemImage: "car.fill")
                } description: {
                    Text(viewModel.errorMessage ?? "This cab request could not be loaded.")
                }
            }
        }
        .background(Color.conveneBackground)
        .navigationTitle("Cab Request")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.load(taskId: taskId, using: appState.cabService)
        }
        .refreshable {
            await viewModel.load(taskId: taskId, using: appState.cabService)
        }
        .sheet(isPresented: $showAssignSheet) {
            if let task = viewModel.task {
                AssignCabSheet(task: task) { assignment in
                    let ok = await viewModel.assign(assignment: assignment, using: appState.cabService)
                    if ok { await onMutated() }
                    return ok
                }
            }
        }
        .sheet(isPresented: $showNotifySheet) {
            if let task = viewModel.task {
                NotifyTransportSheet(task: task, notifications: viewModel.notifications) { audience, message in
                    await viewModel.notify(audience: audience, message: message, using: appState.cabService)
                }
            }
        }
        .alert("Cancel this request?", isPresented: $showCancelDialog) {
            TextField("Reason (optional)", text: $cancelReason)
            Button("Keep request", role: .cancel) {}
            Button("Cancel request", role: .destructive) {
                Task {
                    await viewModel.cancel(reason: cancelReason, using: appState.cabService)
                    cancelReason = ""
                    await onMutated()
                }
            }
        } message: {
            Text("The requester and assigned driver should be informed. This can't be undone.")
        }
    }

    // MARK: - Content

    private func content(for task: StaffAllotmentTask) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                header(for: task)

                if let errorMessage = viewModel.errorMessage {
                    Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(Color.googleRed)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if task.transportStatus == .cancelled {
                    cancellationCard(for: task)
                }

                tripCard(for: task)

                fleetCard(for: task)

                statusUpdatesCard(for: task)

                notificationsCard

                if task.transportStatus.isActive {
                    actions(for: task)
                }
            }
            .padding(Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.xxl)
        }
    }

    private func header(for task: StaffAllotmentTask) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .top) {
                Text(task.title)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.conveneTextPrimary)

                Spacer()

                statusBadge(task.transportStatus)
            }

            Text(task.statusUpdatesSummary)
                .font(.subheadline)
                .foregroundStyle(Color.conveneTextSecondary)

            Text("Updated \(task.updatedAt.formatted(date: .abbreviated, time: .shortened))")
                .font(.caption)
                .foregroundStyle(Color.conveneTextTertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .conveneCardSurface()
    }

    private func statusBadge(_ status: TransportRequestStatus) -> some View {
        Label(status.displayName, systemImage: status.systemImage)
            .font(.caption.weight(.semibold))
            .foregroundStyle(status.tint)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xs)
            .background(status.tint.opacity(0.12), in: Capsule())
            .accessibilityLabel("Status: \(status.displayName)")
    }

    private func cancellationCard(for task: StaffAllotmentTask) -> some View {
        Label(
            task.cancellationReason.map { "Cancelled — \($0)" } ?? "This request was cancelled.",
            systemImage: "xmark.circle.fill"
        )
        .font(.subheadline)
        .foregroundStyle(Color.googleRed)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .background(Color.googleRed.opacity(0.08), in: RoundedRectangle(cornerRadius: Theme.Radius.lg))
    }

    private func tripCard(for task: StaffAllotmentTask) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            sectionTitle("Trip details")

            detailRow("Pickup", TransportMeta.pickupLabel(for: task))

            if let start = task.startTime {
                detailRow("Expected pickup", start.formatted(date: .abbreviated, time: .shortened))
            }

            if let notes = task.selfServeMeta?.notes ?? task.desc, !notes.isEmpty {
                detailRow("Notes", notes)
            }

            if let mapsUrl = task.selfServeMeta?.mapsUrl ?? task.fleetMeta?.mapsUrl,
               let url = URL(string: mapsUrl) {
                Link(destination: url) {
                    Label("Open pickup pin in Maps", systemImage: "link")
                        .font(.subheadline)
                        .foregroundStyle(Color.conveneAccent)
                }
                .accessibilityHint("Opens the pickup location in your browser")
            }

            detailRow("Requested", task.createdAt.formatted(date: .abbreviated, time: .shortened))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .conveneFormSurface()
    }

    @ViewBuilder
    private func fleetCard(for task: StaffAllotmentTask) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                sectionTitle("Fleet / vendor cab")

                Spacer()

                if task.transportStatus.isActive {
                    Button(task.fleetMeta == nil ? "Assign" : "Edit") {
                        showAssignSheet = true
                    }
                    .font(.subheadline.weight(.medium))
                    .tint(Color.conveneAccent)
                    .accessibilityLabel(task.fleetMeta == nil ? "Assign a cab" : "Edit cab assignment")
                }
            }

            if let fleet = task.fleetMeta, TransportMeta.isFleetRecorded(in: fleet) {
                detailRow("Vehicle", "\(fleet.regNo) · \(fleet.carModel)")
                detailRow("Car type", fleet.carType.displayName)
                detailRow("Driver", fleet.driverName)
                detailRow("Driver contact", fleet.driverContact)
                detailRow("Requested by", fleet.requestedBy)
            } else {
                Text("No cab recorded yet.")
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .conveneFormSurface()
    }

    private func statusUpdatesCard(for task: StaffAllotmentTask) -> some View {
        NavigationLink {
            StatusTimelineEditorView(
                target: .transport(task.id),
                title: "\(task.title) Status",
                service: appState.statusUpdateService
            )
        } label: {
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: "clock.arrow.circlepath")
                    .foregroundStyle(Color.conveneAccent)
                    .frame(width: 34, height: 34)
                    .background(Color.conveneAccent.opacity(0.12), in: Circle())

                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Status updates")
                        .font(.headline)
                        .foregroundStyle(Color.conveneTextPrimary)
                    Text("Add, edit or remove operational updates")
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                }

                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.conveneTextTertiary)
            }
            .padding(Theme.Spacing.lg)
            .conveneFormSurface()
        }
        .buttonStyle(.plain)
    }

    private var notificationsCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                sectionTitle("Notifications")

                Spacer()

                Button {
                    showNotifySheet = true
                } label: {
                    Label("Notify", systemImage: "bell.badge.fill")
                        .font(.subheadline.weight(.medium))
                }
                .tint(Color.conveneAccent)
                .accessibilityLabel("Send a notification")
            }

            if viewModel.notifications.isEmpty {
                Text("Nothing sent for this request yet.")
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextTertiary)
            } else {
                ForEach(viewModel.notifications) { notification in
                    notificationRow(notification)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .conveneFormSurface()
    }

    private func notificationRow(_ notification: TransportNotification) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack {
                Label(notification.audience.displayName, systemImage: notification.audience.systemImage)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.conveneAccent)

                Spacer()

                Text(notification.sentAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextTertiary)
            }

            Text(notification.message)
                .font(.subheadline)
                .foregroundStyle(Color.conveneTextPrimary)

            Text("Sent by \(notification.sentBy)")
                .font(.caption)
                .foregroundStyle(Color.conveneTextTertiary)
        }
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }

    private func actions(for task: StaffAllotmentTask) -> some View {
        VStack(spacing: Theme.Spacing.md) {
            if task.transportStatus == .allotted {
                PrimaryButton(
                    title: "Mark trip done",
                    systemImage: "checkmark.circle.fill",
                    isLoading: viewModel.isMutating
                ) {
                    Task {
                        await viewModel.complete(using: appState.cabService)
                        await onMutated()
                    }
                }
            }

            Button(role: .destructive) {
                showCancelDialog = true
            } label: {
                Label("Cancel request", systemImage: "xmark.circle")
                    .font(.body.weight(.medium))
                    .frame(maxWidth: .infinity)
                    .frame(height: Theme.Size.controlHeight)
            }
            .buttonStyle(.bordered)
            .tint(Color.googleRed)
            .disabled(viewModel.isMutating)
            .accessibilityHint("Cancels this cab request")
        }
    }

    // MARK: - Small pieces

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .foregroundStyle(Color.conveneTextPrimary)
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(Color.conveneTextSecondary)
            Spacer(minLength: Theme.Spacing.md)
            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.conveneTextPrimary)
                .multilineTextAlignment(.trailing)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack {
        TransportDetailView(taskId: UUID(uuidString: "C1000002-0000-4000-8000-000000000002")!)
    }
    .environment(AppState())
}
