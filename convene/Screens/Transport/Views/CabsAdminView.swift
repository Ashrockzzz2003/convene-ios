//
//  CabsAdminView.swift
//  convene
//
//  Admin workflow — transport staff allotment tasks and fleet assignment.
//

import SwiftUI

struct CabsAdminView: View {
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
        .padding(.bottom, 72)
        .refreshable {
            await viewModel.load(using: appState.cabService)
        }
        .task {
            if viewModel.tasks.isEmpty {
                await viewModel.load(using: appState.cabService)
            }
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
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(Color.googleRed)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                ForEach(viewModel.tasks) { task in
                    cabTaskCard(task)
                }
            }
            .padding(Theme.Spacing.lg)
        }
    }

    private func cabTaskCard(_ task: StaffAllotmentTask) -> some View {
        let fleetAssigned = TransportMeta.isFleetRecorded(in: task.fleetMeta)
        let statusLabel = fleetAssigned ? "Assigned" : "Pending"
        let statusTint: Color = fleetAssigned ? .googleGreen : .googleYellow

        return VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(task.title)
                        .font(.headline)
                        .foregroundStyle(Color.conveneTextPrimary)

                    if let start = task.startTime {
                        Text(start.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundStyle(Color.conveneTextTertiary)
                    }
                }

                Spacer()

                Text(statusLabel)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(statusTint)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(statusTint.opacity(0.12), in: Capsule())
            }

            Label(TransportMeta.pickupLabel(for: task), systemImage: "location.fill")
                .font(.subheadline)
                .foregroundStyle(Color.conveneTextSecondary)

            if let notes = task.selfServeMeta?.notes ?? task.desc, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .lineLimit(2)
            }

            HStack {
                if let mapsUrl = task.selfServeMeta?.mapsUrl ?? task.fleetMeta?.mapsUrl, !mapsUrl.isEmpty {
                    Label("Maps link", systemImage: "link")
                        .font(.caption)
                        .foregroundStyle(Color.conveneAccent)
                }

                Spacer()

                if !fleetAssigned {
                    Button("Assign cab") {
                        taskToAssign = task
                    }
                    .font(.subheadline.weight(.medium))
                    .tint(Color.conveneAccent)
                } else if let fleet = task.fleetMeta {
                    Text("\(fleet.driverName) · \(fleet.regNo)")
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(Theme.Spacing.lg)
        .conveneCardSurface()
    }
}

#Preview {
    CabsAdminView()
        .environment(AppState())
}
