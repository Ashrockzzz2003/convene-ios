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

    /// Synchronous preview entry — skips async loading entirely.
    init(previewViewModel: FinanceViewModel) {
        _viewModel = State(initialValue: previewViewModel)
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
            .background(Color.conveneBackground)
            .navigationTitle("Finance")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if viewModel.selectedSection == .procurements {
                        statusFilterMenu
                    } else {
                        Button {
                            isCreatingBill = true
                        } label: {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel("New bill")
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

    private var statusFilterMenu: some View {
        Menu {
            Button("All statuses") { viewModel.statusFilter = nil }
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
            Image(
                systemName: viewModel.statusFilter == nil
                    ? "line.3.horizontal.decrease"
                    : "line.3.horizontal.decrease.circle.fill"
            )
        }
        .accessibilityLabel("Filter procurements")
    }

    private var procurementList: some View {
        List {
            Section {
                if viewModel.filteredProcurements.isEmpty {
                    ContentUnavailableView.search(text: viewModel.searchText)
                        .listRowBackground(Color.clear)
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
                    Text(viewModel.statusFilter?.title ?? "Requests")
                    Spacer()
                    Text("\(viewModel.filteredProcurements.count)")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    private var billList: some View {
        List {
            Section {
                if viewModel.filteredBills.isEmpty {
                    ContentUnavailableView.search(text: viewModel.searchText)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(viewModel.filteredBills) { bill in
                        NavigationLink {
                            BillDetailScreen(billID: bill.id, viewModel: viewModel)
                        } label: {
                            BillRow(bill: bill)
                        }
                    }
                }
            } header: {
                HStack {
                    Text("Bills")
                    Spacer()
                    Text("\(viewModel.filteredBills.count)")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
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
        Text(status.title)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(status.tint)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xs)
            .background(status.tint.opacity(0.12), in: Capsule())
            .accessibilityLabel("Status: \(status.title)")
    }
}

struct BillStatusBadge: View {
    let status: BillStatus

    var body: some View {
        Text(status.title)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(status.tint)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xs)
            .background(status.tint.opacity(0.12), in: Capsule())
            .accessibilityLabel("Status: \(status.title)")
    }
}

struct FinanceMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(.caption)
                .foregroundStyle(Color.conveneTextTertiary)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.conveneTextPrimary)
                .lineLimit(1)
        }
    }
}

private struct ProcurementRow: View {
    let procurement: FinanceProcurement

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(procurement.title)
                        .font(.headline)
                        .foregroundStyle(Color.conveneTextPrimary)

                    Label(
                        "\(procurement.vendorName) · \(procurement.venueName)",
                        systemImage: "storefront"
                    )
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .lineLimit(1)
                }

                Spacer()

                FinanceStatusBadge(status: procurement.status)
            }

            HStack(spacing: Theme.Spacing.xl) {
                FinanceMetric(title: "Amount", value: procurement.amount.formatted)
                FinanceMetric(
                    title: "Needed by",
                    value: procurement.neededBy.formatted(date: .abbreviated, time: .omitted)
                )
            }

            Divider()

            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "clock.arrow.circlepath")
                Text("Requested by \(procurement.requestedBy)")
                    .lineLimit(1)
                Spacer()
                Text(procurement.updatedAt, style: .relative)
            }
            .font(.caption)
            .foregroundStyle(Color.conveneTextTertiary)
        }
        .padding(.vertical, Theme.Spacing.sm)
    }
}

struct BillRow: View {
    let bill: FinanceBill

    private var isOverdue: Bool {
        bill.dueOn < .now && bill.status != .paid && bill.status != .cancelled
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(bill.billNumber)
                        .font(.headline)
                        .foregroundStyle(Color.conveneTextPrimary)

                    Label(bill.vendorName, systemImage: "storefront")
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                        .lineLimit(1)
                }

                Spacer()

                BillStatusBadge(status: bill.status)
            }

            HStack(spacing: Theme.Spacing.xl) {
                FinanceMetric(title: "Amount", value: bill.amount.formatted)
                FinanceMetric(
                    title: "Due",
                    value: bill.dueOn.formatted(date: .abbreviated, time: .omitted)
                )
            }

            Divider()

            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "clock.arrow.circlepath")
                Text(
                    isOverdue
                        ? "Overdue"
                        : "Due \(bill.dueOn.formatted(.relative(presentation: .named)))"
                )
                .lineLimit(1)
                Spacer()
                Text(bill.updatedAt, style: .relative)
            }
            .font(.caption)
            .foregroundStyle(isOverdue ? Color.googleRed : Color.conveneTextTertiary)
        }
        .padding(.vertical, Theme.Spacing.sm)
    }
}

extension BillStatus {
    var tint: Color {
        switch self {
        case .draft: Color.conveneTextSecondary
        case .submitted: .googleYellow
        case .paid: .googleGreen
        case .cancelled: Color.conveneTextTertiary
        }
    }
}

#Preview {
    let seed = MockFinanceService.previewSeed()
    let viewModel = FinanceViewModel(service: MockFinanceService())
    viewModel.procurements = seed.procurements
    viewModel.bills = seed.bills
    return FinanceView(previewViewModel: viewModel)
}
