//
//  FinanceView.swift
//  convene
//

import SwiftUI

struct FinanceView: View {
    @State private var viewModel: FinanceViewModel
    @State private var isCreatingBill = false

    init(service: any FinanceService = MockFinanceService()) {
        _viewModel = State(initialValue: FinanceViewModel(service: service))
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.procurements.isEmpty && viewModel.bills.isEmpty {
                    ProgressView("Loading finance…")
                } else {
                    content
                }
            }
            .navigationTitle("Finance")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if viewModel.selectedSection == .bills {
                        Button {
                            isCreatingBill = true
                        } label: {
                            Label("New Bill", systemImage: "plus")
                        }
                    }
                }
            }
        }
        .searchable(text: $viewModel.searchText, prompt: searchPrompt)
        .task {
            if viewModel.procurements.isEmpty && viewModel.bills.isEmpty {
                await viewModel.load()
            }
        }
        .refreshable {
            await viewModel.load()
        }
        .sheet(isPresented: $isCreatingBill) {
            BillEditorSheet(
                title: "New Bill",
                procurements: viewModel.procurements,
                initialDraft: BillDraft()
            ) { draft in
                await viewModel.createBill(draft)
            }
        }
        .alert(
            "Finance Error",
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

    private var content: some View {
        VStack(spacing: 0) {
            Picker("Finance section", selection: $viewModel.selectedSection) {
                ForEach(FinanceViewModel.Section.allCases) { section in
                    Text(section.rawValue).tag(section)
                }
            }
            .pickerStyle(.segmented)
            .padding()

            switch viewModel.selectedSection {
            case .procurements:
                procurementList
            case .bills:
                billList
            }
        }
    }

    private var procurementList: some View {
        List {
            Section {
                if viewModel.filteredProcurements.isEmpty {
                    ContentUnavailableView.search(text: viewModel.searchText)
                } else {
                    ForEach(viewModel.filteredProcurements) { procurement in
                        NavigationLink {
                            ProcurementDetailScreen(
                                procurementID: procurement.id,
                                viewModel: viewModel
                            )
                        } label: {
                            ProcurementRow(procurement: procurement)
                        }
                    }
                }
            } header: {
                HStack {
                    Text("\(viewModel.filteredProcurements.count) requests")
                    Spacer()
                    Menu {
                        Button("All statuses") {
                            viewModel.statusFilter = nil
                        }
                        Divider()
                        ForEach(FinanceWorkflowStatus.allCases) { status in
                            Button {
                                viewModel.statusFilter = status
                            } label: {
                                if viewModel.statusFilter == status {
                                    Label(status.title, systemImage: "checkmark")
                                } else {
                                    Text(status.title)
                                }
                            }
                        }
                    } label: {
                        Label(
                            viewModel.statusFilter?.title ?? "Status",
                            systemImage: "line.3.horizontal.decrease.circle"
                        )
                        .textCase(nil)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var billList: some View {
        List {
            if viewModel.filteredBills.isEmpty {
                ContentUnavailableView.search(text: viewModel.searchText)
            } else {
                ForEach(viewModel.filteredBills) { bill in
                    NavigationLink {
                        BillDetailScreen(billID: bill.id, viewModel: viewModel)
                    } label: {
                        BillRow(bill: bill)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var searchPrompt: String {
        viewModel.selectedSection == .procurements
            ? "Title, vendor, venue, requester"
            : "Bill number or vendor"
    }
}

struct FinanceStatusBadge: View {
    let status: FinanceWorkflowStatus

    var body: some View {
        Label(status.title, systemImage: status.systemImage)
            .font(.caption.weight(.semibold))
            .foregroundStyle(status.tint)
    }
}

private struct ProcurementRow: View {
    let procurement: FinanceProcurement

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(procurement.title)
                    .font(.headline)
                Spacer()
                Text(procurement.amount.formatted)
                    .font(.subheadline.weight(.semibold))
            }
            Text("\(procurement.vendorName) · \(procurement.venueName)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            FinanceStatusBadge(status: procurement.status)
        }
        .padding(.vertical, 4)
    }
}

struct BillRow: View {
    let bill: FinanceBill

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(bill.billNumber)
                    .font(.headline)
                Spacer()
                Text(bill.amount.formatted)
                    .font(.subheadline.weight(.semibold))
            }
            Text(bill.vendorName)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack {
                Text(bill.status.title)
                Spacer()
                Text("Due \(bill.dueOn.formatted(date: .abbreviated, time: .omitted))")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    FinanceView()
}
