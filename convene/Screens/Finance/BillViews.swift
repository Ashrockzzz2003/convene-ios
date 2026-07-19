//
//  BillViews.swift
//  convene
//

import SwiftUI

struct BillDetailScreen: View {
    @Environment(AppState.self) private var appState

    let billID: UUID
    @Bindable var viewModel: FinanceViewModel

    @State private var isEditing = false
    @State private var isConfirmingCancellation = false

    var body: some View {
        Group {
            if let bill = viewModel.bill(id: billID) {
                List {
                    Section("Bill") {
                        LabeledContent("Number", value: bill.billNumber)
                        LabeledContent("Vendor", value: bill.vendorName)
                        LabeledContent("Amount", value: bill.amount.formatted)
                        LabeledContent("Status", value: bill.status.title)
                        LabeledContent(
                            "Issued",
                            value: bill.issuedOn.formatted(date: .long, time: .omitted)
                        )
                        LabeledContent(
                            "Due",
                            value: bill.dueOn.formatted(date: .long, time: .omitted)
                        )
                    }

                    if !bill.notes.isEmpty {
                        Section("Notes") {
                            Text(bill.notes)
                        }
                    }

                    Section("Operations") {
                        NavigationLink {
                            StatusTimelineEditorView(
                                target: .bill(bill.id),
                                title: "\(bill.billNumber) Status",
                                service: appState.statusUpdateService
                            )
                        } label: {
                            Label("Status updates", systemImage: "clock.arrow.circlepath")
                        }
                    }

                    Section("Procurement") {
                        if let procurementID = bill.procurementID,
                           let procurement = viewModel.procurement(id: procurementID) {
                            NavigationLink {
                                ProcurementDetailScreen(
                                    procurementID: procurementID,
                                    viewModel: viewModel
                                )
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(procurement.title)
                                    Text(procurement.amount.formatted)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        } else {
                            Text("Not linked")
                                .foregroundStyle(.secondary)
                        }
                    }

                    if bill.status != .cancelled {
                        Section {
                            Button(role: .destructive) {
                                isConfirmingCancellation = true
                            } label: {
                                Label("Cancel Bill", systemImage: "xmark.circle")
                            }
                        }
                    }
                }
                .toolbar {
                    if bill.status != .cancelled {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Edit") {
                                isEditing = true
                            }
                        }
                    }
                }
                .sheet(isPresented: $isEditing) {
                    BillEditorSheet(
                        title: "Edit Bill",
                        procurements: viewModel.procurements,
                        initialDraft: BillDraft(bill: bill)
                    ) { draft in
                        await viewModel.updateBill(id: bill.id, draft: draft)
                    }
                }
            } else {
                ContentUnavailableView(
                    "Bill Unavailable",
                    systemImage: "doc.text.magnifyingglass"
                )
            }
        }
        .navigationTitle(viewModel.bill(id: billID)?.billNumber ?? "Bill")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable {
            await viewModel.load()
        }
        .confirmationDialog(
            "Cancel Bill?",
            isPresented: $isConfirmingCancellation,
            titleVisibility: .visible
        ) {
            Button("Cancel Bill", role: .destructive) {
                Task {
                    await viewModel.cancelBill(id: billID)
                }
            }
            Button("Keep Bill", role: .cancel) {}
        } message: {
            Text("The bill remains in the finance record with a cancelled status.")
        }
    }
}

struct BillEditorSheet: View {
    let title: String
    let procurements: [FinanceProcurement]
    let onSave: (BillDraft) async -> Bool

    @Environment(\.dismiss) private var dismiss
    @State private var draft: BillDraft
    @State private var amountText: String
    @State private var isSaving = false

    init(
        title: String,
        procurements: [FinanceProcurement],
        initialDraft: BillDraft,
        onSave: @escaping (BillDraft) async -> Bool
    ) {
        self.title = title
        self.procurements = procurements
        self.onSave = onSave
        _draft = State(initialValue: initialDraft)
        _amountText = State(initialValue: Self.amountString(initialDraft.amount))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Bill") {
                    TextField("Bill number", text: $draft.billNumber)
                        .textInputAutocapitalization(.characters)
                    TextField("Vendor", text: $draft.vendorName)
                    TextField("Amount in rupees", text: $amountText)
                        .keyboardType(.decimalPad)
                    Picker("Status", selection: $draft.status) {
                        ForEach(BillStatus.allCases.filter { $0 != .cancelled }) { status in
                            Text(status.title).tag(status)
                        }
                    }
                }

                Section("Dates") {
                    DatePicker(
                        "Issued",
                        selection: $draft.issuedOn,
                        displayedComponents: .date
                    )
                    DatePicker(
                        "Due",
                        selection: $draft.dueOn,
                        in: draft.issuedOn...,
                        displayedComponents: .date
                    )
                }

                Section("Link") {
                    Picker("Procurement", selection: $draft.procurementID) {
                        Text("None").tag(nil as UUID?)
                        ForEach(procurements) { procurement in
                            Text(procurement.title).tag(Optional(procurement.id))
                        }
                    }
                }

                Section("Notes") {
                    TextEditor(text: $draft.notes)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let amount else { return }
                        draft.amount = Money(rupees: amount)
                        isSaving = true
                        Task {
                            if await onSave(draft) {
                                dismiss()
                            }
                            isSaving = false
                        }
                    }
                    .disabled(!isValid || isSaving)
                }
            }
            .interactiveDismissDisabled(isSaving)
        }
    }

    private var amount: Decimal? {
        Decimal(
            string: amountText.replacingOccurrences(of: ",", with: ""),
            locale: Locale(identifier: "en_US_POSIX")
        )
    }

    private var isValid: Bool {
        !draft.billNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !draft.vendorName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && (amount ?? 0) > 0
            && draft.dueOn >= draft.issuedOn
    }

    private static func amountString(_ money: Money) -> String {
        guard money.paise != 0 else { return "" }
        return NSDecimalNumber(decimal: money.rupees).stringValue
    }
}

#Preview("New Bill") {
    BillEditorSheet(
        title: "New Bill",
        procurements: [],
        initialDraft: BillDraft()
    ) { _ in true }
}
