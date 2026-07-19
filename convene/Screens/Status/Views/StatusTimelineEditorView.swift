//
//  StatusTimelineEditorView.swift
//  convene
//

import SwiftUI

struct StatusTimelineEditorView: View {
    let target: StatusTarget
    let title: String
    let service: StatusUpdateService
    let initialEntries: [StatusUpdateEntry]

    @State private var viewModel = StatusTimelineViewModel()
    @State private var editingEntry: StatusUpdateEntry?
    @State private var entryToDelete: StatusUpdateEntry?
    @State private var isCreating = false

    init(
        target: StatusTarget,
        title: String,
        service: StatusUpdateService = MockStatusUpdateService(),
        initialEntries: [StatusUpdateEntry] = []
    ) {
        self.target = target
        self.title = title
        self.service = service
        self.initialEntries = initialEntries
    }

    var body: some View {
        List {
            if let errorMessage = viewModel.errorMessage {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.googleRed)
                }
            }

            Section {
                ForEach(viewModel.entries) { entry in
                    timelineRow(entry)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if entry.source == .manual {
                                editingEntry = entry
                            }
                        }
                        .swipeActions {
                            if entry.source == .manual {
                                Button(role: .destructive) {
                                    entryToDelete = entry
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                }
            } header: {
                HStack {
                    Text("Updates")
                    Spacer()
                    Text("\(viewModel.entries.count)")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.conveneBackground)
        .overlay {
            if viewModel.isLoading && viewModel.entries.isEmpty {
                ProgressView("Loading updates…")
            } else if !viewModel.isLoading && viewModel.entries.isEmpty {
                ContentUnavailableView(
                    "No status updates",
                    systemImage: "clock.arrow.circlepath",
                    description: Text("Add a manual update to start the timeline.")
                )
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isCreating = true
                } label: {
                    Label("Add status", systemImage: "plus")
                }
            }
        }
        .task {
            await viewModel.load(target: target, using: service)
            if viewModel.entries.isEmpty && !initialEntries.isEmpty {
                for entry in initialEntries {
                    try? await service.create(entry)
                }
                await viewModel.load(target: target, using: service)
            }
        }
        .refreshable { await viewModel.load(target: target, using: service) }
        .sheet(isPresented: $isCreating) {
            editor(nil)
        }
        .sheet(item: $editingEntry) { entry in
            editor(entry)
        }
        .confirmationDialog(
            "Delete this status update?",
            isPresented: Binding(
                get: { entryToDelete != nil },
                set: { if !$0 { entryToDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete update", role: .destructive) {
                guard let entry = entryToDelete else { return }
                Task {
                    await viewModel.delete(entry, target: target, using: service)
                    entryToDelete = nil
                }
            }
            Button("Keep update", role: .cancel) {
                entryToDelete = nil
            }
        } message: {
            Text("This removes the manual update from the entity timeline.")
        }
    }

    private func timelineRow(_ entry: StatusUpdateEntry) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            Image(systemName: entry.source == .aiGenerated ? "sparkles" : entry.category.systemImage)
                .foregroundStyle(entry.category.tint)
                .frame(width: 34, height: 34)
                .background(entry.category.tint.opacity(0.12), in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack {
                    Text(entry.source.displayName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(entry.category.tint)
                    Spacer()
                    Text(entry.createdAt, style: .relative)
                        .font(.caption2)
                        .foregroundStyle(Color.conveneTextTertiary)
                }
                Text(entry.message)
                    .font(.body)
                    .foregroundStyle(Color.conveneTextPrimary)
                if let author = entry.authorName {
                    Text(author)
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                }
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
        .accessibilityHint(entry.source == .manual ? "Double tap to edit" : "AI-generated read-only update")
    }

    private func editor(_ existing: StatusUpdateEntry?) -> some View {
        StatusUpdateEditorSheet(
            target: target,
            existing: existing,
            service: service
        ) {
            await viewModel.load(target: target, using: service)
        }
    }
}

private struct StatusUpdateEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let target: StatusTarget
    let existing: StatusUpdateEntry?
    let service: StatusUpdateService
    let onSaved: () async -> Void

    @State private var message: String
    @State private var category: StatusUpdateCategory
    @State private var isSaving = false
    @State private var errorMessage: String?

    init(
        target: StatusTarget,
        existing: StatusUpdateEntry?,
        service: StatusUpdateService,
        onSaved: @escaping () async -> Void
    ) {
        self.target = target
        self.existing = existing
        self.service = service
        self.onSaved = onSaved
        _message = State(initialValue: existing?.message ?? "")
        _category = State(initialValue: existing?.category ?? .info)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Update") {
                    TextField("What changed?", text: $message, axis: .vertical)
                        .lineLimit(4...8)
                    Picker("Category", selection: $category) {
                        ForEach(StatusUpdateCategory.allCases, id: \.rawValue) { category in
                            Label(category.displayName, systemImage: category.systemImage)
                                .tag(category)
                        }
                    }
                }
                if let errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                            .foregroundStyle(Color.googleRed)
                    }
                }
            }
            .navigationTitle(existing == nil ? "New status update" : "Edit status update")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { Task { await save() } }
                        .disabled(message.trimmed.isEmpty || isSaving)
                }
            }
        }
    }

    private func save() async {
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let entry = StatusUpdateEntry(
            id: existing?.id ?? UUID(),
            target: target,
            message: message.trimmed,
            category: category,
            source: .manual,
            authorName: existing?.authorName ?? "Current user",
            createdAt: existing?.createdAt ?? .now,
            updatedAt: .now
        )
        do {
            if existing == nil {
                try await service.create(entry)
            } else {
                try await service.update(entry)
            }
            await onSaved()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        StatusTimelineEditorView(
            target: .venue(MockVenueCatalog.hallId),
            title: "Main Auditorium"
        )
    }
}
