//
//  AccommodationRequestSheet.swift
//  convene
//

import SwiftUI

@MainActor
struct AccommodationRequestSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = AccommodationRequestViewModel()

    let service: any AccommodationService
    let requesterID: UUID
    var onSubmitted: () -> Void = {}

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    requestForCard

                    if viewModel.draft.requestFor == .someoneElse {
                        guestCard
                    }

                    stayCard

                    if let errorMessage = viewModel.errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(Color.googleRed)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .background(Color.conveneBackground)
            .safeAreaInset(edge: .bottom) {
                submitBar
            }
            .navigationTitle("Request stay")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.large])
    }

    private var requestForCard: some View {
        FormSectionCard(title: "Who is this for?") {
            Picker("Request for", selection: binding(\.requestFor)) {
                ForEach(AccommodationRequestFor.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.segmented)

            Text(
                viewModel.draft.requestFor == .myself
                    ? "The request will use your signed-in profile."
                    : "Add the guest's contact details so the stay team can follow up."
            )
            .font(.caption)
            .foregroundStyle(Color.conveneTextSecondary)
        }
    }

    private var guestCard: some View {
        FormSectionCard(title: "Guest details") {
            FormField(label: "Guest name") {
                TextField("Full name", text: binding(\.guestName))
                    .textContentType(.name)
            }
            FormField(label: "Email") {
                TextField("guest@example.com", text: binding(\.guestEmail))
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            FormField(label: "Phone", isOptional: true) {
                TextField("+91 …", text: binding(\.guestPhone))
                    .textContentType(.telephoneNumber)
                    .keyboardType(.phonePad)
            }
        }
    }

    private var stayCard: some View {
        FormSectionCard(title: "Stay preferences") {
            FormField(label: "Preferred room type") {
                Picker("", selection: binding(\.preferredType)) {
                    ForEach(AccommodationRoomType.allCases) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .tint(Color.conveneTextPrimary)
            }

            FormField(label: "Check-in") {
                DatePicker(
                    "",
                    selection: binding(\.checkIn),
                    in: Date.now...,
                    displayedComponents: [.date]
                )
                .labelsHidden()
                .tint(Color.conveneAccent)
            }

            FormField(label: "Check-out") {
                DatePicker(
                    "",
                    selection: binding(\.checkOut),
                    in: viewModel.draft.checkIn...,
                    displayedComponents: [.date]
                )
                .labelsHidden()
                .tint(Color.conveneAccent)
            }

            FormField(label: "Notes", isOptional: true) {
                TextField("Accessibility, roommate or arrival notes…", text: binding(\.notes), axis: .vertical)
                    .lineLimit(3...6)
            }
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
                    if await viewModel.submit(using: service, requesterID: requesterID) {
                        onSubmitted()
                        dismiss()
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(.bar)
    }

    private func binding<Value>(
        _ keyPath: WritableKeyPath<AccommodationRequestDraft, Value>
    ) -> Binding<Value> {
        Binding(
            get: { viewModel.draft[keyPath: keyPath] },
            set: { viewModel.draft[keyPath: keyPath] = $0 }
        )
    }
}

#Preview {
    AccommodationRequestSheet(
        service: MockAccommodationService(),
        requesterID: AccommodationMockIDs.currentUser
    )
}
