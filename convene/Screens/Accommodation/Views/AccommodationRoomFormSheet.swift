//
//  AccommodationRoomFormSheet.swift
//  convene
//

import SwiftUI

struct AccommodationRoomFormSheet: View {
    enum Mode {
        case create
        case edit(AccommodationRoom)

        var title: String {
            switch self {
            case .create: "Add room"
            case .edit: "Edit room"
            }
        }

        var buttonTitle: String {
            switch self {
            case .create: "Create room"
            case .edit: "Save changes"
            }
        }
    }

    @Environment(\.dismiss) private var dismiss
    @State private var draft: AccommodationRoomDraft
    @State private var isSaving = false
    @State private var errorMessage: String?

    let mode: Mode
    let onSave: (AccommodationRoomDraft) async -> Bool

    init(
        mode: Mode,
        onSave: @escaping (AccommodationRoomDraft) async -> Bool
    ) {
        self.mode = mode
        self.onSave = onSave
        switch mode {
        case .create:
            _draft = State(initialValue: AccommodationRoomDraft())
        case .edit(let room):
            _draft = State(initialValue: AccommodationRoomDraft(room: room))
        }
    }

    private var canSave: Bool {
        !draft.number.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !draft.floor.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        draft.capacity > 0 &&
        !isSaving
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    FormSectionCard(title: "Room details") {
                        FormField(label: "Room number") {
                            TextField("N-101", text: $draft.number)
                                .textInputAutocapitalization(.characters)
                        }

                        FormField(label: "Floor") {
                            TextField("Ground floor", text: $draft.floor)
                        }

                        FormField(label: "Room type") {
                            Picker("", selection: $draft.type) {
                                ForEach(AccommodationRoomType.allCases) { type in
                                    Text(type.rawValue).tag(type)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .tint(Color.conveneTextPrimary)
                        }

                        FormField(label: "Capacity") {
                            Stepper(value: $draft.capacity, in: 1...20) {
                                Text("\(draft.capacity) \(draft.capacity == 1 ? "guest" : "guests")")
                            }
                        }

                        FormField(label: "Notes", isOptional: true) {
                            TextField("Accessibility, amenities or location…", text: $draft.notes, axis: .vertical)
                                .lineLimit(3...6)
                        }
                    }

                    if let errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(Color.googleRed)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(Theme.Spacing.lg)
            }
            .background(Color.conveneBackground)
            .safeAreaInset(edge: .bottom) {
                VStack {
                    PrimaryButton(
                        title: mode.buttonTitle,
                        systemImage: "checkmark",
                        isLoading: isSaving,
                        isEnabled: canSave
                    ) {
                        Task {
                            isSaving = true
                            let succeeded = await onSave(draft)
                            isSaving = false
                            if succeeded {
                                dismiss()
                            } else {
                                errorMessage = "Couldn't save this room. Check the details and try again."
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.vertical, Theme.Spacing.md)
                }
                .background(.bar)
            }
            .navigationTitle(mode.title)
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
}

#Preview {
    AccommodationRoomFormSheet(mode: .create) { _ in true }
}
