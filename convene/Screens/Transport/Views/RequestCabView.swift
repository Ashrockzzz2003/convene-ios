//
//  RequestCabView.swift
//  convene
//
//  Requester workflow — mirrors POST /user-requests/cab and GET /user-requests/my.
//

import SwiftUI

struct RequestCabView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = RequestCabViewModel()
    @State private var showCancelConfirmation = false

    var onSubmitted: () -> Void = {}

    var body: some View {
        @Bindable var viewModel = viewModel

        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                heroHeader

                if viewModel.isLoadingList {
                    HStack(spacing: Theme.Spacing.sm) {
                        ProgressView()
                        Text("Checking for an existing request…")
                            .font(.subheadline)
                            .foregroundStyle(Color.conveneTextSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else if let existing = viewModel.existingRequest {
                    existingRequestCard(existing)
                    feedback
                }

                if viewModel.showForm {
                    tripDetailsForm
                    feedback
                }
            }
            .padding(Theme.Spacing.lg)
            .padding(.bottom, viewModel.showForm ? Theme.Spacing.xxxl : 0)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if viewModel.showForm {
                submitBar
            }
        }
        .task {
            if let userId = requesterUserId {
                await viewModel.loadExisting(using: appState.cabService, requesterUserId: userId)
            }
        }
        .refreshable {
            if let userId = requesterUserId {
                await viewModel.loadExisting(using: appState.cabService, requesterUserId: userId)
            }
        }
    }

    private var requesterUserId: UUID? {
        guard let id = appState.currentUser?.id else { return nil }
        return UUID(uuidString: id)
    }

    private var heroHeader: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            Image(systemName: "car.fill")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Color.conveneAccent)
                .frame(width: 48, height: 48)
                .background(Color.conveneAccent.opacity(0.12), in: RoundedRectangle(cornerRadius: Theme.Radius.md))

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Request a cab")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(Color.conveneTextPrimary)

                Text("One pickup request per guest. Transport ops will assign a vehicle and contact you via your profile.")
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var tripDetailsForm: some View {
        FormSectionCard(title: "Trip details") {
            FormField(label: "Pickup location") {
                Picker("", selection: $viewModel.pickupLocation) {
                    Text("Choose a location")
                        .foregroundStyle(Color.conveneTextTertiary)
                        .tag(Optional<TransportPickupLocation>.none)

                    ForEach(TransportPickupLocation.allCases) { location in
                        Text(location.displayName).tag(Optional(location))
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .tint(viewModel.pickupLocation == nil ? Color.conveneTextSecondary : Color.conveneTextPrimary)
            }

            FormField(label: "Expected pickup or arrival") {
                DatePicker(
                    "",
                    selection: $viewModel.expectedTimeOfArrival,
                    in: Date.now...,
                    displayedComponents: [.date, .hourAndMinute]
                )
                .labelsHidden()
                .datePickerStyle(.compact)
                .tint(Color.conveneAccent)
            }

            FormField(label: "Maps link", isOptional: true) {
                TextField("https://maps.google.com/…", text: $viewModel.mapsUrl)
                    .textContentType(.URL)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            FormField(label: "Notes for transport", isOptional: true) {
                TextField("Flight number, train name, accessibility needs…", text: $viewModel.notes, axis: .vertical)
                    .lineLimit(3...6)
            }
        }
    }

    private func existingRequestCard(_ request: CabUserRequest) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("Your cab request")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(Color.conveneTextPrimary)

                Spacer()

                Text(request.statusLabel)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(request.statusTint)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(request.statusTint.opacity(0.12), in: Capsule())
            }

            detailRow("Pickup", TransportMeta.pickupLabel(for: request.task))
            if let expected = request.expectedPickupAt {
                detailRow("Expected pickup", expected.formatted(date: .abbreviated, time: .shortened))
            }
            detailRow("Cab arranged", request.isCabArranged ? "Yes" : "Not yet")

            ForEach(TransportMeta.fleetSummaryLines(for: request.task), id: \.label) { row in
                detailRow(row.label, row.value)
            }

            if request.isExpectedPickupTimePast && !request.isCabArranged {
                Label(
                    "Your expected pickup time is in the past. Contact transport operations if plans changed.",
                    systemImage: "clock.badge.exclamationmark"
                )
                .font(.footnote)
                .foregroundStyle(Color.conveneTextSecondary)
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.googleYellow.opacity(0.12), in: RoundedRectangle(cornerRadius: Theme.Radius.sm))
            }

            if let notes = request.task.selfServeMeta?.notes, !notes.isEmpty {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Your notes")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.conveneTextTertiary)
                    Text(notes)
                        .font(.subheadline)
                        .foregroundStyle(Color.conveneTextPrimary)
                }
            }

            if request.task.transportStatus.isActive {
                Button(role: .destructive) {
                    showCancelConfirmation = true
                } label: {
                    Label("Cancel this request", systemImage: "xmark.circle")
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                        .frame(height: Theme.Size.controlHeight)
                }
                .buttonStyle(.bordered)
                .tint(Color.googleRed)
                .disabled(viewModel.isSubmitting)
                .accessibilityHint("Cancels your cab request so you can book again")
                .confirmationDialog(
                    "Cancel your cab request?",
                    isPresented: $showCancelConfirmation,
                    titleVisibility: .visible
                ) {
                    Button("Cancel request", role: .destructive) {
                        Task {
                            guard let userId = requesterUserId else { return }
                            await viewModel.cancelExisting(using: appState.cabService, requesterUserId: userId)
                        }
                    }
                    Button("Keep request", role: .cancel) {}
                } message: {
                    Text("Transport operations will be informed. You can book a new cab afterwards.")
                }
            }
        }
        .padding(Theme.Spacing.lg)
        .conveneFormSurface()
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
    }

    @ViewBuilder
    private var feedback: some View {
        if let successMessage = viewModel.successMessage {
            Label(successMessage, systemImage: "checkmark.circle.fill")
                .font(.subheadline)
                .foregroundStyle(Color.googleGreen)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else if let errorMessage = viewModel.errorMessage {
            Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                .font(.subheadline)
                .foregroundStyle(Color.googleRed)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var submitBar: some View {
        VStack(spacing: 0) {
            Divider()

            PrimaryButton(
                title: "Submit request",
                systemImage: "paperplane.fill",
                isLoading: viewModel.isSubmitting,
                isEnabled: viewModel.canSubmit
            ) {
                Task {
                    guard let userId = requesterUserId else { return }
                    await viewModel.submit(using: appState.cabService, requesterUserId: userId)
                    if viewModel.successMessage != nil {
                        onSubmitted()
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(.bar)
    }
}

#Preview {
    RequestCabSheet()
        .environment(AppState())
}
