//
//  StaffAssignmentsView.swift
//  convene
//

import SwiftUI

struct StaffAssignmentsView: View {
    let target: StaffAssignmentTarget
    let title: String
    let service: StaffService

    @State private var assignments: [StaffAssignment] = []
    @State private var members: [StaffMember] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var editingAssignment: StaffAssignment?
    @State private var assignmentToDelete: StaffAssignment?
    @State private var isCreating = false

    init(
        target: StaffAssignmentTarget,
        title: String,
        service: StaffService = MockStaffService()
    ) {
        self.target = target
        self.title = title
        self.service = service
    }

    var body: some View {
        List {
            if let errorMessage {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.googleRed)
                }
            }

            Section {
                ForEach(assignments) { assignment in
                    Button {
                        editingAssignment = assignment
                    } label: {
                        assignmentRow(assignment)
                    }
                    .buttonStyle(.plain)
                    .swipeActions {
                        Button(role: .destructive) {
                            assignmentToDelete = assignment
                        } label: {
                            Label("Remove", systemImage: "trash")
                        }
                    }
                }
            } header: {
                HStack {
                    Text("Assignments")
                    Spacer()
                    Text("\(assignments.count)")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.conveneBackground)
        .overlay {
            if isLoading && assignments.isEmpty {
                ProgressView("Loading assignments…")
            } else if !isLoading && assignments.isEmpty {
                ContentUnavailableView(
                    "No staff assigned",
                    systemImage: "person.2.slash",
                    description: Text("Use Add to create an assignment.")
                )
            }
        }
        .navigationTitle(title)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isCreating = true
                } label: {
                    Label("Add assignment", systemImage: "plus")
                }
            }
        }
        .task { await load() }
        .refreshable { await load() }
        .sheet(isPresented: $isCreating) {
            assignmentEditor(nil)
        }
        .sheet(item: $editingAssignment) { assignment in
            assignmentEditor(assignment)
        }
        .confirmationDialog(
            "Remove this staff assignment?",
            isPresented: Binding(
                get: { assignmentToDelete != nil },
                set: { if !$0 { assignmentToDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Remove assignment", role: .destructive) {
                guard let assignment = assignmentToDelete else { return }
                Task {
                    await delete(assignment)
                    assignmentToDelete = nil
                }
            }
            Button("Keep assignment", role: .cancel) {
                assignmentToDelete = nil
            }
        } message: {
            Text("The staff member remains in the directory and can be assigned again.")
        }
    }

    private func assignmentRow(_ assignment: StaffAssignment) -> some View {
        let member = members.first { $0.id == assignment.staffID }
        return HStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(member?.name ?? "Unknown staff")
                    .font(.body.weight(.medium))
                    .foregroundStyle(Color.conveneTextPrimary)
                Text(assignment.role)
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
            }
            Spacer()
            Text(assignment.status.displayName)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(assignment.status.tint)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xs)
                .background(assignment.status.tint.opacity(0.12), in: Capsule())
        }
        .padding(.vertical, Theme.Spacing.xs)
        .contentShape(Rectangle())
    }

    private func assignmentEditor(_ existing: StaffAssignment?) -> some View {
        StaffAssignmentEditorSheet(
            target: target,
            members: members,
            existing: existing,
            service: service
        ) {
            await load()
        }
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            async let assignmentRequest = service.assignments(for: target)
            async let memberRequest = service.listMembers(query: nil, category: nil)
            (assignments, members) = try await (assignmentRequest, memberRequest)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func delete(_ assignment: StaffAssignment) async {
        do {
            try await service.deleteAssignment(id: assignment.id)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct StaffAssignmentEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let target: StaffAssignmentTarget
    let members: [StaffMember]
    let existing: StaffAssignment?
    let service: StaffService
    let onSaved: () async -> Void

    @State private var memberID: UUID?
    @State private var role: String
    @State private var status: StaffAllotmentStatus
    @State private var startTime = Date()
    @State private var endTime = Date().addingTimeInterval(3_600)
    @State private var hasTimes = false
    @State private var isSaving = false
    @State private var errorMessage: String?

    init(
        target: StaffAssignmentTarget,
        members: [StaffMember],
        existing: StaffAssignment?,
        service: StaffService,
        onSaved: @escaping () async -> Void
    ) {
        self.target = target
        self.members = members
        self.existing = existing
        self.service = service
        self.onSaved = onSaved
        _memberID = State(initialValue: existing?.staffID ?? members.first?.id)
        _role = State(initialValue: existing?.role ?? "")
        _status = State(initialValue: existing?.status ?? .upcoming)
        _startTime = State(initialValue: existing?.startTime ?? .now)
        _endTime = State(initialValue: existing?.endTime ?? .now.addingTimeInterval(3_600))
        _hasTimes = State(initialValue: existing?.startTime != nil)
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Staff member", selection: $memberID) {
                    ForEach(members) { member in
                        Text(member.name).tag(Optional(member.id))
                    }
                }
                TextField("Assignment role", text: $role)
                Picker("Status", selection: $status) {
                    ForEach(StaffAllotmentStatus.allCases, id: \.rawValue) { status in
                        Text(status.displayName).tag(status)
                    }
                }
                Toggle("Set schedule", isOn: $hasTimes)
                if hasTimes {
                    DatePicker("Starts", selection: $startTime)
                    DatePicker("Ends", selection: $endTime, in: startTime...)
                }
                if let errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(Color.googleRed)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.conveneBackground)
            .navigationTitle(existing == nil ? "Add assignment" : "Edit assignment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { Task { await save() } }
                        .disabled(memberID == nil || role.trimmed.isEmpty || isSaving)
                }
            }
        }
    }

    private func save() async {
        guard let memberID else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        let assignment = StaffAssignment(
            id: existing?.id ?? UUID(),
            staffID: memberID,
            target: target,
            role: role.trimmed,
            startTime: hasTimes ? startTime : nil,
            endTime: hasTimes ? endTime : nil,
            status: status
        )
        do {
            try await service.saveAssignment(assignment)
            await onSaved()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
