//
//  PosterFormSheet.swift
//  convene
//
//  Bottom sheet with the create/edit poster form.
//

import SwiftUI

struct PosterFormSheet: View {
    @Environment(\.dismiss) private var dismiss

    let service: PosterService
    @State private var viewModel: PosterFormViewModel
    var onSaved: () -> Void = {}

    /// Actor recorded against mock mutations. A real backend would derive
    /// this from the signed-in user.
    private let actorName = "You"

    init(
        service: PosterService,
        mode: PosterFormViewModel.Mode = .create,
        onSaved: @escaping () -> Void = {}
    ) {
        self.service = service
        self.onSaved = onSaved
        _viewModel = State(initialValue: PosterFormViewModel(mode: mode))
    }

    var body: some View {
        NavigationStack {
            Form {
                basicsSection
                placementSection
                assignmentSection

                if let errorMessage = viewModel.errorMessage {
                    Section {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(viewModel.navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .tint(Color.conveneAccent)
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button(viewModel.mode.isEditing ? "Save" : "Create") {
                        Task {
                            if await viewModel.save(using: service, actorName: actorName) {
                                onSaved()
                                dismiss()
                            }
                        }
                    }
                    .disabled(!viewModel.canSave)
                    .accessibilityLabel(viewModel.mode.isEditing ? "Save changes" : "Create poster")
                }
            }
            .overlay {
                if viewModel.isSaving {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(.ultraThinMaterial.opacity(0.6))
                        .accessibilityLabel("Saving")
                }
            }
            .task {
                await viewModel.loadOptions(using: service)
            }
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.xl)
        .interactiveDismissDisabled(viewModel.isSaving)
    }

    // MARK: - Sections

    private var basicsSection: some View {
        Section {
            TextField("Title", text: $viewModel.title)
                .accessibilityLabel("Poster title")

            TextField("Details (optional)", text: $viewModel.details, axis: .vertical)
                .lineLimit(2...5)
                .accessibilityLabel("Poster details")

            Picker("Type", selection: $viewModel.posterType) {
                ForEach(PosterType.allCases) { type in
                    Label(type.displayName, systemImage: type.systemImage)
                        .tag(type)
                }
            }
            .accessibilityLabel("Poster type")
        } header: {
            Text("Poster")
        } footer: {
            Text(viewModel.posterType.formHint)
        }
    }

    private var placementSection: some View {
        Section {
            if viewModel.isLoadingOptions && viewModel.venues.isEmpty {
                HStack(spacing: Theme.Spacing.sm) {
                    ProgressView()
                    Text("Loading venues…")
                        .font(.subheadline)
                        .foregroundStyle(Color.conveneTextSecondary)
                }
            } else {
                Picker("Venue", selection: $viewModel.selectedVenue) {
                    ForEach(viewModel.venues) { venue in
                        Text(venue.name).tag(PosterVenueRef?.some(venue))
                    }
                }
                .accessibilityLabel("Venue")
                .onChange(of: viewModel.selectedVenue) {
                    Task { await viewModel.reloadEvents(using: service) }
                }

                if !viewModel.events.isEmpty {
                    Picker("Event", selection: $viewModel.selectedEvent) {
                        Text("Venue-wide").tag(PosterEventRef?.none)
                        ForEach(viewModel.events) { event in
                            Text(event.name).tag(PosterEventRef?.some(event))
                        }
                    }
                    .accessibilityLabel("Event")
                }
            }
        } header: {
            Text("Placement")
        } footer: {
            Text("Pick an event to tie the poster to it, or leave it venue-wide.")
        }
    }

    private var assignmentSection: some View {
        Section("Assignment") {
            TextField("Designer (optional)", text: $viewModel.assignedDesigner)
                .accessibilityLabel("Assigned designer")

            Toggle("Has due date", isOn: $viewModel.hasDueDate.animation())
                .accessibilityLabel("Has due date")

            if viewModel.hasDueDate {
                DatePicker(
                    "Due",
                    selection: $viewModel.dueDate,
                    displayedComponents: [.date, .hourAndMinute]
                )
                .accessibilityLabel("Due date")
            }
        }
    }
}

#Preview("Create") {
    PosterFormSheet(service: MockPosterService())
}

#Preview("Edit") {
    PosterFormSheet(service: MockPosterService(), mode: .edit(MockPosterSeed.posters[1]))
}
