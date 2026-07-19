//
//  StaffDirectoryView.swift
//  convene
//

import SwiftUI

struct StaffDirectoryView: View {
    let service: StaffService

    @State private var viewModel = StaffDirectoryViewModel()
    @State private var editorMember: StaffMember?
    @State private var isCreating = false

    init(service: StaffService = MockStaffService()) {
        self.service = service
    }

    var body: some View {
        List {
            if let errorMessage = viewModel.errorMessage {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                        .foregroundStyle(Color.googleRed)
                }
            }

            Section {
                Picker("Category", selection: $viewModel.category) {
                    Text("All staff").tag(Optional<StaffCategory>.none)
                    ForEach(StaffCategory.allCases) { category in
                        Text(category.displayName).tag(Optional(category))
                    }
                }
                .pickerStyle(.menu)
            }

            Section {
                ForEach(viewModel.members) { member in
                    Button {
                        editorMember = member
                    } label: {
                        staffRow(member)
                    }
                    .buttonStyle(.plain)
                    .swipeActions {
                        Button(role: .destructive) {
                            Task { await viewModel.delete(member, using: service) }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            } header: {
                Text("\(viewModel.members.count) people")
            }
        }
        .overlay {
            if viewModel.isLoading && viewModel.members.isEmpty {
                ProgressView("Loading staff…")
            } else if !viewModel.isLoading && viewModel.members.isEmpty {
                ContentUnavailableView.search(text: viewModel.query)
            }
        }
        .searchable(text: $viewModel.query, prompt: "Name or email")
        .navigationTitle("Staff")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isCreating = true
                } label: {
                    Label("Add staff", systemImage: "plus")
                }
            }
        }
        .task(id: "\(viewModel.query)|\(viewModel.category?.rawValue ?? "ALL")") {
            try? await Task.sleep(for: .milliseconds(200))
            guard !Task.isCancelled else { return }
            await viewModel.load(using: service)
        }
        .refreshable { await viewModel.load(using: service) }
        .sheet(isPresented: $isCreating) {
            StaffEditorSheet(service: service) {
                await viewModel.load(using: service)
            }
        }
        .sheet(item: $editorMember) { member in
            StaffEditorSheet(service: service, member: member) {
                await viewModel.load(using: service)
            }
        }
    }

    private func staffRow(_ member: StaffMember) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: member.category == .student ? "graduationcap.fill" : "person.fill")
                .foregroundStyle(member.isAvailable ? Color.conveneAccent : Color.conveneTextTertiary)
                .frame(width: 36, height: 36)
                .background(Color.conveneAccent.opacity(0.1), in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(member.name)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Color.conveneTextPrimary)
                Text("\(member.category.displayName) · \(member.email)")
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.conveneTextTertiary)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens staff editor")
    }
}

#Preview {
    NavigationStack {
        StaffDirectoryView()
    }
}
