//
//  StaffEditorSheet.swift
//  convene
//

import SwiftUI

struct StaffEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let service: StaffService
    let existing: StaffMember?
    let onSaved: () async -> Void

    @State private var name: String
    @State private var email: String
    @State private var phone: String
    @State private var category: StaffCategory
    @State private var selectedVerticals: Set<Vertical>
    @State private var isAvailable: Bool
    @State private var isSaving = false
    @State private var errorMessage: String?

    init(
        service: StaffService,
        member: StaffMember? = nil,
        onSaved: @escaping () async -> Void
    ) {
        self.service = service
        self.existing = member
        self.onSaved = onSaved
        _name = State(initialValue: member?.name ?? "")
        _email = State(initialValue: member?.email ?? "")
        _phone = State(initialValue: member?.phone ?? "")
        _category = State(initialValue: member?.category ?? .student)
        _selectedVerticals = State(initialValue: member?.verticals ?? [])
        _isAvailable = State(initialValue: member?.isAvailable ?? true)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Contact") {
                    TextField("Name", text: $name)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    TextField("Phone", text: $phone)
                        .keyboardType(.phonePad)
                }

                Section("Role") {
                    Picker("Category", selection: $category) {
                        ForEach(StaffCategory.allCases) { category in
                            Text(category.displayName).tag(category)
                        }
                    }
                    Toggle("Available for assignment", isOn: $isAvailable)
                }

                Section("Verticals") {
                    ForEach(Vertical.allCases.filter { $0 != .all }) { vertical in
                        Toggle(
                            vertical.displayName,
                            isOn: Binding(
                                get: { selectedVerticals.contains(vertical) },
                                set: { enabled in
                                    if enabled {
                                        selectedVerticals.insert(vertical)
                                    } else {
                                        selectedVerticals.remove(vertical)
                                    }
                                }
                            )
                        )
                    }
                }

                if let errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                            .foregroundStyle(Color.googleRed)
                    }
                }
            }
            .navigationTitle(existing == nil ? "New staff member" : "Edit staff member")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await save() }
                    }
                    .disabled(!canSave || isSaving)
                }
            }
            .overlay {
                if isSaving {
                    ProgressView()
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: Theme.Radius.md))
                }
            }
        }
    }

    private var canSave: Bool {
        !name.trimmed.isEmpty && email.isValidEmail
    }

    private func save() async {
        guard canSave else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let member = StaffMember(
            id: existing?.id ?? UUID(),
            name: name.trimmed,
            email: email.trimmed.lowercased(),
            phone: phone.trimmed,
            category: category,
            verticals: selectedVerticals,
            isAvailable: isAvailable
        )

        do {
            try await service.saveMember(member)
            await onSaved()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
