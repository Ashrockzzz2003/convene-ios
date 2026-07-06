//
//  AssignCabSheet.swift
//  convene
//
//  Admin workflow — record fleet / vendor cab on a transport task meta.
//

import SwiftUI

struct AssignCabSheet: View {
    let task: StaffAllotmentTask
    let onAssign: (TransportFleetAssignment) async -> Bool

    @Environment(\.dismiss) private var dismiss
    @State private var assignment: TransportFleetAssignment
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    private let isoFormatter = ISO8601DateFormatter()

    init(task: StaffAllotmentTask, onAssign: @escaping (TransportFleetAssignment) async -> Bool) {
        self.task = task
        self.onAssign = onAssign
        _assignment = State(initialValue: TransportMeta.assignmentPrefill(from: task))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    requestSummary

                    FormSectionCard(title: "Fleet / vendor cab") {
                        FormField(label: "Requested by") {
                            TextField("Name or desk label", text: $assignment.requestedBy)
                        }
                        FormField(label: "Registration number") {
                            TextField("TN 09 AB 1234", text: $assignment.regNo)
                                .textInputAutocapitalization(.characters)
                        }
                        FormField(label: "Car model") {
                            TextField("Innova, Etios…", text: $assignment.carModel)
                        }
                        FormField(label: "Car type") {
                            Picker("", selection: $assignment.carType) {
                                ForEach(TransportCarType.allCases) { type in
                                    Text(type.displayName).tag(type)
                                }
                            }
                            .pickerStyle(.menu)
                            .labelsHidden()
                        }
                        FormField(label: "Driver name") {
                            TextField("Driver full name", text: $assignment.driverName)
                        }
                        FormField(label: "Driver contact") {
                            TextField("+91 …", text: $assignment.driverContact)
                                .keyboardType(.phonePad)
                        }
                        FormField(label: "Pickup location") {
                            Picker("", selection: $assignment.pickupLocation) {
                                ForEach(TransportPickupLocation.allCases) { location in
                                    Text(location.displayName).tag(location)
                                }
                            }
                            .pickerStyle(.menu)
                            .labelsHidden()
                        }
                        FormField(label: "Expected arrival") {
                            DatePicker("", selection: expectedDateBinding, displayedComponents: [.date, .hourAndMinute])
                                .labelsHidden()
                                .datePickerStyle(.compact)
                                .tint(Color.conveneAccent)
                        }
                        FormField(label: "Maps link", isOptional: true) {
                            TextField("https://maps.google.com/…", text: mapsUrlBinding)
                                .keyboardType(.URL)
                                .textInputAutocapitalization(.never)
                        }
                    }

                    if let errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(Color.googleRed)
                    }
                }
                .padding(Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.xxxl)
            }
            .background(Color.conveneBackground)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 0) {
                    Divider()
                    PrimaryButton(
                        title: "Assign cab",
                        systemImage: "checkmark",
                        isLoading: isSubmitting,
                        isEnabled: canSubmit
                    ) {
                        Task { await assign() }
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.vertical, Theme.Spacing.md)
                }
                .background(.bar)
            }
            .navigationTitle("Assign Cab")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }

    private var canSubmit: Bool {
        !assignment.requestedBy.trimmed.isEmpty
            && !assignment.regNo.trimmed.isEmpty
            && !assignment.driverName.trimmed.isEmpty
            && !assignment.driverContact.trimmed.isEmpty
            && !assignment.carModel.trimmed.isEmpty
    }

    private var expectedDateBinding: Binding<Date> {
        Binding(
            get: {
                isoFormatter.date(from: assignment.expectedTimeOfArrival) ?? .now
            },
            set: { newValue in
                assignment.expectedTimeOfArrival = isoFormatter.string(from: newValue)
            }
        )
    }

    private var mapsUrlBinding: Binding<String> {
        Binding(
            get: { assignment.mapsUrl ?? "" },
            set: { assignment.mapsUrl = $0.trimmed.isEmpty ? nil : $0.trimmed }
        )
    }

    private var requestSummary: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(task.title)
                .font(.headline)
                .foregroundStyle(Color.conveneTextPrimary)

            Label(TransportMeta.pickupLabel(for: task), systemImage: "location.fill")
                .font(.subheadline)
                .foregroundStyle(Color.conveneTextSecondary)

            if let notes = task.selfServeMeta?.notes ?? task.desc, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .conveneFormSurface()
    }

    private func assign() async {
        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        if await onAssign(assignment) {
            dismiss()
        } else {
            errorMessage = "Assignment failed. Try again."
        }
    }
}

#Preview {
    AssignCabSheet(
        task: StaffAllotmentTask(
            id: UUID(),
            title: "Cab request — Meera S.",
            desc: "VIP guest",
            statusUpdatesSummary: "No status update yet",
            vertical: .transport,
            isOffline: true,
            startTime: .now,
            endTime: nil,
            selfServeMeta: SelfServeCabRequestMeta(
                requesterUserId: UUID(),
                pickupLocation: .airport,
                expectedTimeOfArrival: ISO8601DateFormatter().string(from: .now),
                notes: "VIP guest"
            ),
            fleetMeta: nil,
            status: .upcoming,
            assigneeUserId: nil,
            createdAt: .now,
            updatedAt: .now
        ),
        onAssign: { _ in true }
    )
}
