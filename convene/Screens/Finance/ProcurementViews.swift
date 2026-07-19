//
//  ProcurementViews.swift
//  convene
//

import SwiftUI

struct ProcurementDetailScreen: View {
    @Environment(AppState.self) private var appState

    let procurementID: UUID
    @Bindable var viewModel: FinanceViewModel

    @State private var isAddingComment = false
    @State private var commentToEdit: FinanceComment?
    @State private var commentToRemove: FinanceComment?
    @State private var workflowAction: FinanceWorkflowStatus?

    var body: some View {
        Group {
            if let procurement = viewModel.procurement(id: procurementID) {
                detailList(procurement)
            } else {
                ContentUnavailableView(
                    "Procurement Unavailable",
                    systemImage: "doc.text.magnifyingglass"
                )
            }
        }
        .navigationTitle(viewModel.procurement(id: procurementID)?.title ?? "Procurement")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable {
            await viewModel.load()
        }
        .sheet(isPresented: $isAddingComment) {
            CommentEditorSheet(title: "Add Comment", initialText: "") { body in
                await viewModel.addComment(body, procurementID: procurementID)
                return viewModel.errorMessage == nil
            }
        }
        .sheet(item: $commentToEdit) { comment in
            CommentEditorSheet(title: "Edit Comment", initialText: comment.body) { body in
                await viewModel.editComment(
                    body,
                    procurementID: procurementID,
                    commentID: comment.id
                )
                return viewModel.errorMessage == nil
            }
        }
        .confirmationDialog(
            workflowAction == .approved ? "Approve Procurement?" : "Reject Procurement?",
            isPresented: Binding(
                get: { workflowAction != nil },
                set: { if !$0 { workflowAction = nil } }
            ),
            titleVisibility: .visible
        ) {
            if let workflowAction {
                Button(
                    workflowAction == .approved ? "Approve" : "Reject",
                    role: workflowAction == .rejected ? .destructive : nil
                ) {
                    Task {
                        await viewModel.setStatus(workflowAction, procurementID: procurementID)
                        self.workflowAction = nil
                    }
                }
            }
            Button("Cancel", role: .cancel) {
                workflowAction = nil
            }
        } message: {
            Text("This records the decision in the procurement timeline.")
        }
        .confirmationDialog(
            "Remove Comment?",
            isPresented: Binding(
                get: { commentToRemove != nil },
                set: { if !$0 { commentToRemove = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Remove", role: .destructive) {
                guard let commentToRemove else { return }
                Task {
                    await viewModel.removeComment(
                        procurementID: procurementID,
                        commentID: commentToRemove.id
                    )
                    self.commentToRemove = nil
                }
            }
            Button("Cancel", role: .cancel) {
                commentToRemove = nil
            }
        }
    }

    private func detailList(_ procurement: FinanceProcurement) -> some View {
        List {
            statusSection(procurement)

            Section("Request") {
                LabeledContent("Amount", value: procurement.amount.formatted)
                LabeledContent("Category", value: procurement.category)
                LabeledContent("Venue", value: procurement.venueName)
                LabeledContent("Requested by", value: procurement.requestedBy)
                LabeledContent("Vendor", value: procurement.vendorName)
                LabeledContent(
                    "Needed by",
                    value: procurement.neededBy.formatted(date: .long, time: .omitted)
                )
            }

            Section("Purpose") {
                Text(procurement.purpose)
            }

            Section("Operations") {
                NavigationLink {
                    StatusTimelineEditorView(
                        target: .procurement(procurement.id),
                        title: "\(procurement.title) Status",
                        service: appState.statusUpdateService
                    )
                } label: {
                    Label("Status updates", systemImage: "clock.arrow.circlepath")
                }
            }

            reviewSection(procurement)

            Section {
                if procurement.comments.isEmpty {
                    Text("No comments yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(procurement.comments) { comment in
                        commentRow(comment)
                    }
                }
            } header: {
                HStack {
                    Text("Comments")
                    Spacer()
                    Button {
                        isAddingComment = true
                    } label: {
                        Label("Add Comment", systemImage: "plus")
                            .labelStyle(.iconOnly)
                    }
                    .accessibilityLabel("Add Comment")
                }
            }

            Section("Linked Bills") {
                if procurement.linkedBillIDs.isEmpty {
                    Text("No bills linked.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(procurement.linkedBillIDs, id: \.self) { billID in
                        if let bill = viewModel.bill(id: billID) {
                            NavigationLink {
                                BillDetailScreen(billID: bill.id, viewModel: viewModel)
                            } label: {
                                BillRow(bill: bill)
                            }
                        }
                    }
                }
            }

            timelineSection(procurement)
        }
    }

    // MARK: - Status

    private func statusSection(_ procurement: FinanceProcurement) -> some View {
        Section {
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: "indianrupeesign.circle.fill")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Vertical.finance.tint)
                    .frame(width: 44, height: 44)
                    .background(
                        Vertical.finance.tint.opacity(0.12),
                        in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                    )
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(procurement.category)
                        .font(.body.weight(.medium))
                        .foregroundStyle(Color.conveneTextPrimary)
                    Text(procurement.amount.formatted)
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                }

                Spacer()

                FinanceStatusBadge(status: procurement.status)
            }
            .accessibilityElement(children: .combine)

            reviewProgressRail(procurement)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
    }

    private func reviewProgressRail(_ procurement: FinanceProcurement) -> some View {
        let currentIndex: Int = switch procurement.status {
        case .draft: 0
        case .pendingApproval, .rejected: 1
        case .approved: 2
        case .cancelled: -1
        }

        let accessibilityLabel: String = switch procurement.status {
        case .cancelled: "Review progress: cancelled"
        case .rejected: "Review progress: rejected during approval"
        default: "Review progress: \(procurement.status.title)"
        }

        return ReviewProgressRail(
            steps: [
                FinanceWorkflowStatus.draft.title,
                FinanceWorkflowStatus.pendingApproval.title,
                FinanceWorkflowStatus.approved.title,
            ],
            currentIndex: currentIndex,
            isRejected: procurement.status == .rejected,
            isCancelled: procurement.status == .cancelled,
            accessibilityLabel: accessibilityLabel
        )
    }

    // MARK: - Review actions

    @ViewBuilder
    private func reviewSection(_ procurement: FinanceProcurement) -> some View {
        switch procurement.status {
        case .draft, .rejected:
            Section("Review") {
                Button {
                    Task {
                        await viewModel.setStatus(.pendingApproval, procurementID: procurementID)
                    }
                } label: {
                    Label("Submit for Approval", systemImage: "paperplane.fill")
                        .foregroundStyle(Color.conveneAccent)
                }
                .accessibilityLabel("Submit for approval")
            }
        case .pendingApproval:
            Section("Review") {
                Button {
                    workflowAction = .approved
                } label: {
                    Label("Approve", systemImage: "checkmark.seal.fill")
                        .foregroundStyle(Color.googleGreen)
                }
                .accessibilityLabel("Approve procurement")

                Button(role: .destructive) {
                    workflowAction = .rejected
                } label: {
                    Label("Reject…", systemImage: "xmark.seal.fill")
                }
                .accessibilityLabel("Reject procurement")
            }
        case .approved, .cancelled:
            EmptyView()
        }
    }

    // MARK: - Comments & timeline

    private func commentRow(_ comment: FinanceComment) -> some View {
        ReviewCommentRow(
            authorName: comment.authorName,
            badge: "v\(comment.version)",
            message: comment.body,
            date: comment.updatedAt
        )
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                commentToRemove = comment
            } label: {
                Label("Remove", systemImage: "trash")
            }
            Button {
                commentToEdit = comment
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            .tint(Color.conveneAccent)
        }
    }

    @ViewBuilder
    private func timelineSection(_ procurement: FinanceProcurement) -> some View {
        let events = procurement.timeline.sorted { $0.occurredAt > $1.occurredAt }

        Section("Timeline") {
            if events.isEmpty {
                Text("No activity yet.")
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextTertiary)
            } else {
                ForEach(Array(events.enumerated()), id: \.element.id) { index, event in
                    ReviewTimelineRow(
                        systemImage: timelineIcon(for: event),
                        tint: timelineTint(for: event),
                        message: event.title,
                        detail: event.detail,
                        footnote: event.occurredAt.formatted(.relative(presentation: .named)),
                        isLast: index == events.count - 1
                    )
                }
            }
        }
    }

    private func timelineIcon(for event: FinanceTimelineEvent) -> String {
        let title = event.title.lowercased()
        if title.contains("approved") { return "checkmark.seal.fill" }
        if title.contains("rejected") { return "xmark.seal.fill" }
        if title.contains("comment") { return "text.bubble.fill" }
        if title.contains("bill") { return "doc.text.fill" }
        if title.contains("created") || title.contains("requested") { return "plus.circle.fill" }
        return "clock.arrow.circlepath"
    }

    private func timelineTint(for event: FinanceTimelineEvent) -> Color {
        let title = event.title.lowercased()
        if title.contains("approved") { return .googleGreen }
        if title.contains("rejected") { return .googleRed }
        return Color.conveneAccent
    }
}

private struct CommentEditorSheet: View {
    let title: String
    let onSave: (String) async -> Bool

    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    @State private var isSaving = false

    init(
        title: String,
        initialText: String,
        onSave: @escaping (String) async -> Bool
    ) {
        self.title = title
        self.onSave = onSave
        _text = State(initialValue: initialText)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Comment") {
                    TextEditor(text: $text)
                        .frame(minHeight: 140)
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
                        isSaving = true
                        Task {
                            if await onSave(text) {
                                dismiss()
                            }
                            isSaving = false
                        }
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSaving)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
