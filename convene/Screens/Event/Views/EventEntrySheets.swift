//
//  EventEntrySheets.swift
//  convene
//
//  Add-entry sheet (registered multi-select or ad-hoc walk-in form) and
//  edit-entry sheet for the event gate check-in flow.
//

import SwiftUI

// MARK: - Add entry

struct AddEntrySheet: View {
    enum Source: String, CaseIterable, Identifiable {
        case registered = "Registered"
        case adHoc = "Walk-in"

        var id: String { rawValue }
    }

    let eventName: String
    @Bindable var viewModel: EventEntriesViewModel
    let service: EventService

    @Environment(\.dismiss) private var dismiss
    @State private var source: Source = .registered
    @State private var selectedAttendeeIds: Set<UUID> = []
    @State private var attendeeSearch = ""
    @State private var sharedGateNote = ""
    @State private var draft = EventEntryDraft()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Entry source", selection: $source) {
                    ForEach(Source.allCases) { source in
                        Text(source.rawValue).tag(source)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                switch source {
                case .registered:
                    registeredPicker
                case .adHoc:
                    adHocForm
                }
            }
            .background(Color.conveneBackground)
            .navigationTitle("Add Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                addButton
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.vertical, Theme.Spacing.md)
                    .background(.bar)
            }
            .alert(
                "Couldn't Add Entry",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "Something went wrong.")
            }
            .task {
                if !viewModel.hasLoadedOnce {
                    await viewModel.load(using: service)
                }
            }
        }
        .presentationDetents([.large])
    }

    // MARK: Registered

    private var filteredAttendees: [RegisteredAttendee] {
        let available = viewModel.availableAttendees
        let query = attendeeSearch.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return available }
        return available.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || $0.email.localizedCaseInsensitiveContains(query)
                || ($0.organization?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    private var registeredPicker: some View {
        List {
            if viewModel.availableAttendees.isEmpty {
                ContentUnavailableView {
                    Label("Everyone's In", systemImage: "checkmark.seal.fill")
                } description: {
                    Text("All registered attendees for \(eventName) have been checked in.")
                }
            } else {
                Section {
                    ForEach(filteredAttendees) { attendee in
                        attendeeRow(attendee)
                    }
                } header: {
                    Text("\(viewModel.availableAttendees.count) not checked in")
                } footer: {
                    Text("Tap to select one or more attendees to check in.")
                }

                Section("Gate note (applies to all selected)") {
                    TextField("Optional note", text: $sharedGateNote, axis: .vertical)
                        .lineLimit(1...3)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .searchable(text: $attendeeSearch, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search attendees")
    }

    private func attendeeRow(_ attendee: RegisteredAttendee) -> some View {
        let isSelected = selectedAttendeeIds.contains(attendee.id)
        return Button {
            if isSelected {
                selectedAttendeeIds.remove(attendee.id)
            } else {
                selectedAttendeeIds.insert(attendee.id)
            }
        } label: {
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Color.conveneAccent : Color.conveneTextTertiary)

                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(attendee.name)
                        .foregroundStyle(Color.conveneTextPrimary)
                    Text([attendee.organization, attendee.email].compactMap { $0 }.joined(separator: " · "))
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                        .lineLimit(1)
                }
            }
        }
        .accessibilityLabel("\(attendee.name)\(isSelected ? ", selected" : "")")
        .accessibilityHint(isSelected ? "Deselects this attendee" : "Selects this attendee for check-in")
    }

    // MARK: Ad-hoc

    private var adHocForm: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                FormField(label: "Attendee name") {
                    TextField("Full name", text: $draft.attendeeName)
                        .textContentType(.name)
                }

                FormField(label: "Email", isOptional: true) {
                    TextField("name@example.com", text: $draft.email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                FormField(label: "Organization", isOptional: true) {
                    TextField("Company or institution", text: $draft.organization)
                }

                FormField(label: "Gate note", isOptional: true) {
                    TextField("e.g. Walk-in press pass", text: $draft.gateNote, axis: .vertical)
                        .lineLimit(1...3)
                }
            }
            .padding(Theme.Spacing.lg)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: Save

    private var canAdd: Bool {
        switch source {
        case .registered: !selectedAttendeeIds.isEmpty
        case .adHoc: draft.isValid
        }
    }

    private var addButtonTitle: String {
        switch source {
        case .registered:
            selectedAttendeeIds.count > 1
                ? "Check In \(selectedAttendeeIds.count) Attendees"
                : "Check In Attendee"
        case .adHoc:
            "Add Walk-in Entry"
        }
    }

    private var addButton: some View {
        PrimaryButton(
            title: addButtonTitle,
            systemImage: "person.crop.circle.badge.checkmark",
            isLoading: viewModel.isPerformingAction,
            isEnabled: canAdd
        ) {
            Task { await add() }
        }
    }

    private func add() async {
        let success: Bool
        switch source {
        case .registered:
            success = await viewModel.addRegistered(
                attendeeIds: Array(selectedAttendeeIds),
                gateNote: sharedGateNote,
                enteredBy: "Gate desk",
                using: service
            )
        case .adHoc:
            success = await viewModel.addAdHoc(
                draft: draft,
                enteredBy: "Gate desk",
                using: service
            )
        }
        if success {
            dismiss()
        }
    }
}

// MARK: - Edit entry

struct EditEntrySheet: View {
    let entry: EventEntry
    @Bindable var viewModel: EventEntriesViewModel
    let service: EventService

    @Environment(\.dismiss) private var dismiss
    @State private var draft: EventEntryDraft

    init(entry: EventEntry, viewModel: EventEntriesViewModel, service: EventService) {
        self.entry = entry
        self.viewModel = viewModel
        self.service = service
        _draft = State(initialValue: EventEntryDraft(from: entry))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: entry.kind.systemImage)
                        Text("\(entry.kind.displayName) entry · checked in \(entry.enteredAt.formatted(date: .abbreviated, time: .shortened))")
                    }
                    .font(.caption)
                    .foregroundStyle(entry.kind.tint)
                    .frame(maxWidth: .infinity, alignment: .leading)

                    FormField(label: "Attendee name") {
                        TextField("Full name", text: $draft.attendeeName)
                            .disabled(entry.kind == .registered)
                            .foregroundStyle(
                                entry.kind == .registered
                                    ? Color.conveneTextTertiary
                                    : Color.conveneTextPrimary
                            )
                    }

                    if entry.kind == .registered {
                        Text("Names of registered attendees come from the registration list and can't be edited here.")
                            .font(.caption)
                            .foregroundStyle(Color.conveneTextTertiary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    FormField(label: "Email", isOptional: true) {
                        TextField("name@example.com", text: $draft.email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }

                    FormField(label: "Organization", isOptional: true) {
                        TextField("Company or institution", text: $draft.organization)
                    }

                    FormField(label: "Gate note", isOptional: true) {
                        TextField("e.g. VIP seating", text: $draft.gateNote, axis: .vertical)
                            .lineLimit(1...3)
                    }
                }
                .padding(Theme.Spacing.lg)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.conveneBackground)
            .navigationTitle("Edit Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(
                    title: "Save Changes",
                    systemImage: "checkmark",
                    isLoading: viewModel.isPerformingAction,
                    isEnabled: draft.isValid
                ) {
                    Task {
                        if await viewModel.update(entryId: entry.id, draft: draft, using: service) {
                            dismiss()
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.vertical, Theme.Spacing.md)
                .background(.bar)
            }
            .alert(
                "Couldn't Save Entry",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "Something went wrong.")
            }
        }
        .presentationDetents([.large])
    }
}

#Preview("Add entry") {
    AddEntrySheet(
        eventName: "Opening Keynote",
        viewModel: EventEntriesViewModel(
            eventId: UUID(uuidString: "E1000001-0000-4000-8000-000000000001")!
        ),
        service: MockEventService()
    )
}
