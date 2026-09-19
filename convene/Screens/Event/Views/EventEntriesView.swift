//
//  EventEntriesView.swift
//  convene
//
//  Gate check-in for an event (`/event/:id/entry`): view entries, add from
//  the registered attendee list or ad-hoc, edit, and remove.
//

import SwiftUI

struct EventEntriesView: View {
    let event: VenueEvent
    let service: EventService

    @State private var viewModel: EventEntriesViewModel
    @State private var isAddingEntry = false
    @State private var entryToEdit: EventEntry?
    @State private var entryToRemove: EventEntry?

    init(event: VenueEvent, service: EventService) {
        self.event = event
        self.service = service
        _viewModel = State(initialValue: EventEntriesViewModel(eventId: event.id))
    }

    /// Synchronous preview entry — skips async loading entirely.
    init(
        event: VenueEvent,
        service: EventService,
        previewViewModel: EventEntriesViewModel
    ) {
        self.event = event
        self.service = service
        _viewModel = State(initialValue: previewViewModel)
    }

    var body: some View {
        Group {
            if viewModel.isLoading && !viewModel.hasLoadedOnce {
                ProgressView("Loading entries…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                entriesList
            }
        }
        .navigationTitle("Entries")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $viewModel.searchText, prompt: "Name, organization, email")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isAddingEntry = true
                } label: {
                    Label("Add Entry", systemImage: "plus")
                }
                .accessibilityLabel("Add entry")
            }
        }
        .task {
            if !viewModel.hasLoadedOnce {
                await viewModel.load(using: service)
            }
        }
        .refreshable {
            await viewModel.load(using: service)
        }
        .sheet(isPresented: $isAddingEntry) {
            AddEntrySheet(eventName: event.name, viewModel: viewModel, service: service)
        }
        .sheet(item: $entryToEdit) { entry in
            EditEntrySheet(entry: entry, viewModel: viewModel, service: service)
        }
        .confirmationDialog(
            "Remove Entry?",
            isPresented: Binding(
                get: { entryToRemove != nil },
                set: { if !$0 { entryToRemove = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Remove", role: .destructive) {
                guard let entryToRemove else { return }
                Task {
                    await viewModel.remove(entry: entryToRemove, using: service)
                    self.entryToRemove = nil
                }
            }
            Button("Cancel", role: .cancel) {
                entryToRemove = nil
            }
        } message: {
            if let entryToRemove {
                Text("\(entryToRemove.attendeeName) will be removed from the entry list.")
            }
        }
        .alert(
            "Entries Error",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil && !isAddingEntry && entryToEdit == nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "Something went wrong.")
        }
    }

    private var entriesList: some View {
        List {
            Section {
                HStack(spacing: Theme.Spacing.md) {
                    entryStat(count: viewModel.entries.count, label: "Total", tint: Color.conveneAccent)
                    entryStat(count: viewModel.registeredCount, label: "Registered", tint: .googleGreen)
                    entryStat(count: viewModel.walkInCount, label: "Walk-in", tint: .googleYellow)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(
                    "\(viewModel.entries.count) entries: \(viewModel.registeredCount) registered, \(viewModel.walkInCount) walk-in"
                )
            }

            Section {
                if viewModel.entries.isEmpty {
                    ContentUnavailableView {
                        Label("No Entries Yet", systemImage: "person.crop.circle.badge.checkmark")
                    } description: {
                        Text("Check attendees in from the registration list, or add a walk-in.")
                    } actions: {
                        Button("Add Entry") {
                            isAddingEntry = true
                        }
                    }
                } else if viewModel.filteredEntries.isEmpty {
                    ContentUnavailableView.search(text: viewModel.searchText)
                } else {
                    ForEach(viewModel.filteredEntries) { entry in
                        entryRow(entry)
                    }
                }
            } header: {
                if !viewModel.entries.isEmpty {
                    HStack {
                        Text("\(viewModel.filteredEntries.count) shown")
                        Spacer()
                        kindFilterMenu
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var kindFilterMenu: some View {
        Menu {
            Button {
                viewModel.kindFilter = nil
            } label: {
                if viewModel.kindFilter == nil {
                    Label("All entries", systemImage: "checkmark")
                } else {
                    Text("All entries")
                }
            }
            Divider()
            ForEach(EventEntryKind.allCases) { kind in
                Button {
                    viewModel.kindFilter = kind
                } label: {
                    if viewModel.kindFilter == kind {
                        Label(kind.displayName, systemImage: "checkmark")
                    } else {
                        Text(kind.displayName)
                    }
                }
            }
        } label: {
            Label(
                viewModel.kindFilter?.displayName ?? "Kind",
                systemImage: "line.3.horizontal.decrease.circle"
            )
            .textCase(nil)
        }
    }

    private func entryStat(count: Int, label: String, tint: Color) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text("\(count)")
                .font(.title2.weight(.semibold))
                .foregroundStyle(tint)
            Text(label)
                .font(.caption)
                .foregroundStyle(Color.conveneTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
        .background(tint.opacity(0.08), in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
    }

    private func entryRow(_ entry: EventEntry) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            Text(entry.initials)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(entry.kind.tint)
                .frame(width: 40, height: 40)
                .background(entry.kind.tint.opacity(0.14), in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(entry.attendeeName)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Color.conveneTextPrimary)

                if let contact = entry.contactSummary {
                    Text(contact)
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                        .lineLimit(1)
                }

                if let note = entry.gateNote {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextTertiary)
                        .lineLimit(1)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                Label(entry.kind.displayName, systemImage: entry.kind.systemImage)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(entry.kind.tint)
                    .labelStyle(.titleAndIcon)

                Text(entry.enteredAt.formatted(date: .omitted, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(Color.conveneTextTertiary)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                entryToRemove = entry
            } label: {
                Label("Remove", systemImage: "trash")
            }
            Button {
                entryToEdit = entry
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            .tint(.blue)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(entry.attendeeName), \(entry.kind.displayName), entered \(entry.enteredAt.formatted(date: .omitted, time: .shortened))"
        )
    }
}

#Preview("Seeded entries") {
    let event = VenueEvent(
        id: UUID(uuidString: "E1000001-0000-4000-8000-000000000001")!,
        venueId: UUID(),
        name: "Opening Keynote"
    )
    let snapshot = MockEventEntryStore.shared.previewSnapshot(eventId: event.id)
    let viewModel = EventEntriesViewModel(eventId: event.id)
    viewModel.entries = snapshot.entries
    viewModel.roster = snapshot.roster
    viewModel.hasLoadedOnce = true
    return NavigationStack {
        EventEntriesView(
            event: event,
            service: MockEventService(),
            previewViewModel: viewModel
        )
    }
}

#Preview("Empty") {
    NavigationStack {
        EventEntriesView(
            event: VenueEvent(
                id: UUID(uuidString: "E1000003-0000-4000-8000-000000000003")!,
                venueId: UUID(),
                name: "Closing Ceremony"
            ),
            service: MockEventService()
        )
    }
}
