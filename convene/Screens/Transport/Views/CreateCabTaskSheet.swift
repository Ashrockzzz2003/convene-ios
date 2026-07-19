//
//  CreateCabTaskSheet.swift
//  convene
//
//  Admin workflow — create a cab task and record the fleet vehicle in one
//  step (walk-in / phone requests). The task lands directly in Allotted.
//

import SwiftUI

struct CreateCabTaskSheet: View {
    var onCreated: () -> Void = {}

    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var guestName = ""
    @State private var notes = ""
    @State private var assignment = TransportFleetAssignment(
        requestedBy: "",
        regNo: "",
        driverName: "",
        driverContact: "",
        carModel: "",
        carType: .amrita,
        expectedTimeOfArrival: ISO8601DateFormatter().string(from: .now.addingTimeInterval(3_600)),
        pickupLocation: .airport,
        mapsUrl: nil
    )
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    FormSectionCard(title: "Guest") {
                        FormField(label: "Guest name") {
                            TextField("Who is this cab for?", text: $guestName)
                                .textContentType(.name)
                        }
                        FormField(label: "Notes", isOptional: true) {
                            TextField("Flight number, placard text…", text: $notes, axis: .vertical)
                                .lineLimit(3...6)
                        }
                    }

                    FormSectionCard(title: "Fleet / vendor cab") {
                        TransportFleetFormFields(assignment: $assignment)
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
                        title: "Create & allot",
                        systemImage: "checkmark",
                        isLoading: isSubmitting,
                        isEnabled: canSubmit
                    ) {
                        Task { await submit() }
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.vertical, Theme.Spacing.md)
                }
                .background(.bar)
            }
            .navigationTitle("New Cab Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .tint(Color.conveneAccent)
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.xl)
    }

    private var canSubmit: Bool {
        !guestName.trimmed.isEmpty && assignment.isComplete && !isSubmitting
    }

    private func submit() async {
        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        let body = CreateAndAllotCabBody(
            guestName: guestName.trimmed,
            notes: notes.trimmed.isEmpty ? nil : notes.trimmed,
            assignment: assignment
        )

        do {
            try await appState.cabService.createAndAllotCab(body)
            onCreated()
            dismiss()
        } catch {
            errorMessage = "Couldn't create the cab task. Try again."
        }
    }
}

#Preview {
    CreateCabTaskSheet()
        .environment(AppState())
}
