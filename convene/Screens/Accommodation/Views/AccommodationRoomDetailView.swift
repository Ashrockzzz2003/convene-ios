//
//  AccommodationRoomDetailView.swift
//  convene
//

import SwiftUI

@MainActor
struct AccommodationRoomDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState
    @State private var viewModel: AccommodationRoomViewModel
    @State private var showsEdit = false
    @State private var showsAssignment = false
    @State private var showsDeleteConfirmation = false
    @State private var allotmentToRemove: RoomAllotment?

    init(
        room: AccommodationRoom,
        poolID: UUID,
        service: any AccommodationService
    ) {
        _viewModel = State(
            initialValue: AccommodationRoomViewModel(
                room: room,
                poolID: poolID,
                service: service
            )
        )
    }

    var body: some View {
        List {
            Section {
                roomSummary
            }

            if !viewModel.room.notes.isEmpty {
                Section("Room notes") {
                    Text(viewModel.room.notes)
                        .foregroundStyle(Color.conveneTextSecondary)
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.googleRed)
                }
            }

            Section {
                if viewModel.room.allotments.isEmpty {
                    ContentUnavailableView(
                        "No guests allotted",
                        systemImage: "person.2",
                        description: Text("Assign a guest to use one of the available beds.")
                    )
                } else {
                    ForEach(viewModel.room.allotments) { allotment in
                        allotmentRow(allotment)
                            .swipeActions {
                                Button("Unassign", role: .destructive) {
                                    allotmentToRemove = allotment
                                }
                            }
                    }
                }
            } header: {
                HStack {
                    Text("Allotments")
                    Spacer()
                    Text(viewModel.room.occupancyLabel)
                }
            } footer: {
                if viewModel.room.availableBeds == 0 {
                    Text("This room is at capacity. Unassign a guest before adding another.")
                }
            }

            Section("Operations") {
                NavigationLink {
                    StatusTimelineEditorView(
                        target: .accommodationRoom(viewModel.room.id),
                        title: "Room \(viewModel.room.number) Status",
                        service: appState.statusUpdateService
                    )
                } label: {
                    Label("Status updates", systemImage: "clock.arrow.circlepath")
                }
            }

            Section {
                Button(role: .destructive) {
                    showsDeleteConfirmation = true
                } label: {
                    Label("Delete room", systemImage: "trash")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.conveneBackground)
        .navigationTitle("Room \(viewModel.room.number)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Edit") { showsEdit = true }
                Button {
                    showsAssignment = true
                } label: {
                    Image(systemName: "person.badge.plus")
                }
                .disabled(viewModel.room.availableBeds == 0)
                .accessibilityLabel("Assign guest")
            }
        }
        .task {
            await viewModel.refresh()
        }
        .refreshable {
            await viewModel.refresh()
        }
        .sheet(isPresented: $showsEdit) {
            AccommodationRoomFormSheet(mode: .edit(viewModel.room)) { draft in
                do {
                    try await viewModel.service.updateRoom(
                        viewModel.room.id,
                        in: viewModel.poolID,
                        draft: draft
                    )
                    await viewModel.refresh()
                    return true
                } catch {
                    viewModel.errorMessage = error.localizedDescription
                    return false
                }
            }
        }
        .sheet(isPresented: $showsAssignment) {
            RoomAllotmentSheet { draft in
                await viewModel.assign(draft)
            }
        }
        .confirmationDialog(
            "Unassign \(allotmentToRemove?.guest.name ?? "guest")?",
            isPresented: Binding(
                get: { allotmentToRemove != nil },
                set: { if !$0 { allotmentToRemove = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Unassign", role: .destructive) {
                guard let allotment = allotmentToRemove else { return }
                Task {
                    await viewModel.unassign(allotment.id)
                    allotmentToRemove = nil
                }
            }
            Button("Cancel", role: .cancel) {
                allotmentToRemove = nil
            }
        } message: {
            Text("The bed will become available immediately.")
        }
        .confirmationDialog(
            "Delete room \(viewModel.room.number)?",
            isPresented: $showsDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete room", role: .destructive) {
                Task {
                    do {
                        try await viewModel.service.deleteRoom(
                            viewModel.room.id,
                            in: viewModel.poolID
                        )
                        dismiss()
                    } catch {
                        viewModel.errorMessage = error.localizedDescription
                    }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This also removes its allotment records. This action cannot be undone.")
        }
    }

    private var roomSummary: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            HStack {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(viewModel.room.type.rawValue)
                        .font(.title3.weight(.semibold))
                    Text(viewModel.room.floor)
                        .font(.subheadline)
                        .foregroundStyle(Color.conveneTextSecondary)
                }
                Spacer()
                Text(viewModel.room.availableBeds == 0 ? "Full" : "\(viewModel.room.availableBeds) available")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(viewModel.room.availableBeds == 0 ? Color.googleRed : Color.googleGreen)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(
                        (viewModel.room.availableBeds == 0 ? Color.googleRed : Color.googleGreen).opacity(0.12),
                        in: Capsule()
                    )
            }

            HStack(spacing: Theme.Spacing.xl) {
                AccommodationMetric(title: "Capacity", value: "\(viewModel.room.capacity)")
                AccommodationMetric(title: "Allotted", value: "\(viewModel.room.allotments.count)")
                AccommodationMetric(title: "Available", value: "\(viewModel.room.availableBeds)")
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
    }

    private func allotmentRow(_ allotment: RoomAllotment) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: "person.crop.circle.fill")
                .font(.title2)
                .foregroundStyle(Color.conveneAccent)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(allotment.guest.name)
                    .font(.headline)
                Text(allotment.guest.email)
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
                if let notes = allotment.notes {
                    Text(notes)
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextTertiary)
                }
            }
            Spacer()
            Button(role: .destructive) {
                allotmentToRemove = allotment
            } label: {
                Image(systemName: "person.badge.minus")
            }
            .buttonStyle(.borderless)
            .accessibilityLabel("Unassign \(allotment.guest.name)")
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}

struct RoomAllotmentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft = RoomAllotmentDraft()
    @State private var isSaving = false
    @State private var errorMessage: String?

    let onAssign: (RoomAllotmentDraft) async -> Bool

    private var canAssign: Bool {
        !draft.guestName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !draft.email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        draft.email.contains("@") &&
        !isSaving
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    FormSectionCard(title: "Guest details") {
                        FormField(label: "Guest name") {
                            TextField("Full name", text: $draft.guestName)
                                .textContentType(.name)
                        }
                        FormField(label: "Email") {
                            TextField("guest@example.com", text: $draft.email)
                                .textContentType(.emailAddress)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                        FormField(label: "Phone", isOptional: true) {
                            TextField("+91 …", text: $draft.phone)
                                .textContentType(.telephoneNumber)
                                .keyboardType(.phonePad)
                        }
                        FormField(label: "Allotment notes", isOptional: true) {
                            TextField("Meal or accessibility requirements…", text: $draft.notes, axis: .vertical)
                                .lineLimit(3...5)
                        }
                    }

                    if let errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                            .foregroundStyle(Color.googleRed)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(Theme.Spacing.lg)
            }
            .background(Color.conveneBackground)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(
                    title: "Assign room",
                    systemImage: "person.badge.plus",
                    isLoading: isSaving,
                    isEnabled: canAssign
                ) {
                    Task {
                        isSaving = true
                        let succeeded = await onAssign(draft)
                        isSaving = false
                        if succeeded {
                            dismiss()
                        } else {
                            errorMessage = "Couldn't assign this guest. Check the details and try again."
                        }
                    }
                }
                .padding(Theme.Spacing.lg)
                .background(.bar)
            }
            .navigationTitle("Assign guest")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}

#Preview("Room detail") {
    NavigationStack {
        AccommodationRoomDetailView(
            room: AccommodationRoom(
                id: AccommodationMockIDs.room101,
                number: "N-101",
                floor: "Ground floor",
                type: .twin,
                capacity: 2,
                notes: "Near reception",
                allotments: []
            ),
            poolID: AccommodationMockIDs.northPool,
            service: MockAccommodationService()
        )
    }
    .environment(AppState())
}

#Preview("Assign guest") {
    RoomAllotmentSheet { _ in true }
}
