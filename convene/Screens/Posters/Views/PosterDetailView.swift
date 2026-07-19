//
//  PosterDetailView.swift
//  convene
//
//  Poster drill-down: association info, versioned attachments, review
//  actions (approve / reject / cancel / submit), comments, and timeline.
//

import SwiftUI

struct PosterDetailView: View {
    @Environment(AppState.self) private var appState

    let service: PosterService

    @State private var viewModel: PosterDetailViewModel
    @State private var showEditSheet = false
    @State private var showRejectDialog = false
    @State private var showCancelConfirmation = false
    @State private var rejectReason = ""

    /// Actor recorded against mock mutations. A real backend would derive
    /// this from the signed-in user.
    private let actorName = "You"

    init(poster: Poster, service: PosterService) {
        self.service = service
        _viewModel = State(initialValue: PosterDetailViewModel(poster: poster))
    }

    private var poster: Poster { viewModel.poster }

    var body: some View {
        List {
            statusSection
            detailsSection
            attachmentsSection
            statusUpdatesSection
            actionsSection
            commentsSection
            timelineSection
        }
        .listStyle(.insetGrouped)
        .navigationTitle(poster.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !poster.status.isTerminal {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Edit") {
                        showEditSheet = true
                    }
                    .accessibilityLabel("Edit poster")
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            PosterFormSheet(service: service, mode: .edit(poster)) {
                Task { await viewModel.load(using: service) }
            }
        }
        .alert("Reject Poster", isPresented: $showRejectDialog) {
            TextField("Reason", text: $rejectReason)
            Button("Reject", role: .destructive) {
                Task {
                    await viewModel.reject(using: service, reason: rejectReason, reviewerName: actorName)
                    rejectReason = ""
                }
            }
            Button("Keep in Review", role: .cancel) {
                rejectReason = ""
            }
        } message: {
            Text("Tell the designer what needs to change.")
        }
        .confirmationDialog(
            "Cancel this poster?",
            isPresented: $showCancelConfirmation,
            titleVisibility: .visible
        ) {
            Button("Cancel Poster", role: .destructive) {
                Task { await viewModel.cancel(using: service, actorName: actorName) }
            }
            Button("Keep Poster", role: .cancel) {}
        } message: {
            Text("A cancelled poster can't be reopened.")
        }
        .overlay {
            if viewModel.isPerformingAction {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.ultraThinMaterial.opacity(0.6))
                    .accessibilityLabel("Working")
            }
        }
        .task {
            await viewModel.load(using: service)
        }
        .refreshable {
            await viewModel.load(using: service)
        }
    }

    // MARK: - Status

    private var statusSection: some View {
        Section {
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: poster.posterType.systemImage)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(poster.posterType.tint)
                    .frame(width: 44, height: 44)
                    .background(
                        poster.posterType.tint.opacity(0.12),
                        in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                    )
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(poster.posterType.displayName)
                        .font(.body.weight(.medium))
                        .foregroundStyle(Color.conveneTextPrimary)
                    Text("Version \(poster.currentVersion)")
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                }

                Spacer()

                PosterStatusBadge(status: poster.status)
            }
            .accessibilityElement(children: .combine)

            reviewProgressRail

            if let reason = poster.rejectionReason, poster.status == .rejected {
                Label(reason, systemImage: "exclamationmark.bubble.fill")
                    .font(.footnote)
                    .foregroundStyle(Color.googleRed)
                    .accessibilityLabel("Rejection reason: \(reason)")
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
        }
    }

    /// Draft → In Review → Approved rail; rejected/cancelled tint the
    /// current step instead of advancing it.
    private var reviewProgressRail: some View {
        let steps: [PosterStatus] = [.draft, .inReview, .approved]
        let currentIndex: Int = switch poster.status {
        case .draft: 0
        case .inReview, .rejected: 1
        case .approved: 2
        case .cancelled: -1
        }

        return HStack(spacing: Theme.Spacing.xs) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                let isReached = index <= currentIndex
                let tint: Color = if poster.status == .rejected && index == 1 {
                    .googleRed
                } else if poster.status == .cancelled {
                    Color.conveneTextTertiary
                } else if isReached {
                    poster.status == .approved ? .googleGreen : Color.conveneAccent
                } else {
                    Color.conveneFieldBorder
                }

                VStack(spacing: Theme.Spacing.xxs) {
                    Capsule()
                        .fill(isReached ? tint : Color.conveneFieldBorder)
                        .frame(height: 4)
                    Text(step.displayName)
                        .font(.caption2.weight(index == currentIndex ? .semibold : .regular))
                        .foregroundStyle(isReached ? tint : Color.conveneTextTertiary)
                }
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(railAccessibilityLabel)
    }

    private var railAccessibilityLabel: String {
        switch poster.status {
        case .cancelled: "Review progress: cancelled"
        case .rejected: "Review progress: rejected during review"
        default: "Review progress: \(poster.status.displayName)"
        }
    }

    // MARK: - Details

    private var detailsSection: some View {
        Section("Details") {
            LabeledContent("Venue", value: poster.venue.name)

            if let event = poster.event {
                LabeledContent("Event", value: event.name)
            }

            if let details = poster.details {
                Text(details)
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextSecondary)
            }

            LabeledContent("Requested by", value: poster.requestedBy)

            if let designer = poster.assignedDesigner {
                LabeledContent("Designer", value: designer)
            }

            if let dueDate = poster.dueDate {
                LabeledContent("Due") {
                    Text(dueDate, format: .dateTime.day().month().hour().minute())
                        .foregroundStyle(poster.isOverdue ? Color.googleRed : Color.conveneTextSecondary)
                }
                .accessibilityLabel(
                    "Due \(dueDate.formatted(.dateTime.day().month().hour().minute()))"
                    + (poster.isOverdue ? ", overdue" : "")
                )
            }
        }
    }

    // MARK: - Attachments

    @ViewBuilder
    private var attachmentsSection: some View {
        Section("Files") {
            if poster.attachments.isEmpty {
                Text("No artwork uploaded yet.")
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextTertiary)
            } else {
                ForEach(poster.attachments.sorted { $0.version > $1.version }) { attachment in
                    attachmentRow(attachment)
                }
            }
        }
    }

    private func attachmentRow(_ attachment: PosterAttachment) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: attachment.kind.systemImage)
                .font(.body)
                .foregroundStyle(
                    attachment.version == poster.currentVersion
                        ? Color.conveneAccent
                        : Color.conveneTextTertiary
                )
                .frame(width: 28)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(attachment.fileName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.conveneTextPrimary)
                    .lineLimit(1)

                Text(attachmentSubtitle(attachment))
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextSecondary)
            }

            Spacer()

            Text("v\(attachment.version)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(
                    attachment.version == poster.currentVersion
                        ? Color.conveneAccent
                        : Color.conveneTextTertiary
                )
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(attachment.fileName), \(attachment.kind.displayName), version \(attachment.version), \(attachment.formattedFileSize), uploaded by \(attachment.uploadedBy)"
        )
    }

    private func attachmentSubtitle(_ attachment: PosterAttachment) -> String {
        var parts = [attachment.kind.displayName, attachment.formattedFileSize]
        if let dimensions = attachment.formattedDimensions {
            parts.append(dimensions)
        }
        parts.append(attachment.uploadedBy)
        return parts.joined(separator: " · ")
    }

    private var statusUpdatesSection: some View {
        Section("Operations") {
            NavigationLink {
                StatusTimelineEditorView(
                    target: .poster(poster.id),
                    title: "\(poster.title) Status",
                    service: appState.statusUpdateService
                )
            } label: {
                Label("Status updates", systemImage: "clock.arrow.circlepath")
            }
        }
    }

    // MARK: - Actions

    @ViewBuilder
    private var actionsSection: some View {
        if !poster.status.isTerminal {
            Section("Review") {
                if poster.status.canTransition(to: .inReview) {
                    actionButton(
                        "Submit for Review",
                        systemImage: "paperplane.fill",
                        tint: Color.conveneAccent
                    ) {
                        await viewModel.submitForReview(using: service, actorName: actorName)
                    }
                }

                if poster.status.canTransition(to: .approved) {
                    actionButton(
                        "Approve",
                        systemImage: "checkmark.seal.fill",
                        tint: .googleGreen
                    ) {
                        await viewModel.approve(using: service, reviewerName: actorName)
                    }
                }

                if poster.status.canTransition(to: .rejected) {
                    Button(role: .destructive) {
                        showRejectDialog = true
                    } label: {
                        Label("Reject…", systemImage: "xmark.seal.fill")
                    }
                    .disabled(viewModel.isPerformingAction)
                    .accessibilityLabel("Reject poster")
                }

                if poster.status.canTransition(to: .cancelled) {
                    Button(role: .destructive) {
                        showCancelConfirmation = true
                    } label: {
                        Label("Cancel Poster…", systemImage: "slash.circle.fill")
                    }
                    .disabled(viewModel.isPerformingAction)
                    .accessibilityLabel("Cancel poster")
                }
            }
        }
    }

    private func actionButton(
        _ title: String,
        systemImage: String,
        tint: Color,
        action: @escaping () async -> Void
    ) -> some View {
        Button {
            Task { await action() }
        } label: {
            Label(title, systemImage: systemImage)
                .foregroundStyle(tint)
        }
        .disabled(viewModel.isPerformingAction)
        .accessibilityLabel(title)
    }

    // MARK: - Comments

    private var commentsSection: some View {
        Section("Comments") {
            if viewModel.comments.isEmpty {
                Text("No comments yet.")
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextTertiary)
            } else {
                ForEach(viewModel.comments) { comment in
                    commentRow(comment)
                }
            }

            HStack(spacing: Theme.Spacing.sm) {
                TextField("Add a comment", text: $viewModel.commentDraft, axis: .vertical)
                    .lineLimit(1...4)
                    .accessibilityLabel("New comment")

                Button {
                    Task { await viewModel.addComment(using: service, authorName: actorName) }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title3)
                }
                .disabled(
                    viewModel.commentDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        || viewModel.isPerformingAction
                )
                .accessibilityLabel("Post comment")
            }
        }
    }

    private func commentRow(_ comment: PosterComment) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            authorAvatar(comment.authorName)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack(spacing: Theme.Spacing.sm) {
                    Text(comment.authorName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.conveneTextPrimary)

                    Text("v\(comment.version)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.conveneAccent)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, 1)
                        .background(Color.conveneAccent.opacity(0.12), in: Capsule())

                    Spacer()

                    Text(comment.createdAt, format: .relative(presentation: .named))
                        .font(.caption2)
                        .foregroundStyle(Color.conveneTextTertiary)
                }

                Text(comment.message)
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextSecondary)
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(comment.authorName) on version \(comment.version): \(comment.message)"
        )
    }

    private func authorAvatar(_ name: String) -> some View {
        Text(initials(for: name))
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color.conveneAccent)
            .frame(width: 30, height: 30)
            .background(Color.conveneAccent.opacity(0.12), in: Circle())
            .accessibilityHidden(true)
    }

    private func initials(for name: String) -> String {
        let parts = name.split(separator: " ").prefix(2)
        let letters = parts.compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }

    // MARK: - Timeline

    private var timelineSection: some View {
        Section("Timeline") {
            if viewModel.timeline.isEmpty {
                Text("No activity yet.")
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextTertiary)
            } else {
                ForEach(Array(viewModel.timeline.enumerated()), id: \.element.id) { index, entry in
                    timelineRow(entry, isLast: index == viewModel.timeline.count - 1)
                }
            }
        }
    }

    private func timelineRow(_ entry: PosterTimelineEntry, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            VStack(spacing: 0) {
                Image(systemName: entry.kind.systemImage)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(entry.kind.tint)
                    .frame(width: 26, height: 26)
                    .background(entry.kind.tint.opacity(0.12), in: Circle())

                if !isLast {
                    Rectangle()
                        .fill(Color.conveneFieldBorder)
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                        .padding(.vertical, Theme.Spacing.xxs)
                }
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(entry.message)
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextPrimary)

                Text("\(entry.actorName) · \(entry.occurredAt.formatted(.relative(presentation: .named)))")
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextTertiary)
            }
            .padding(.bottom, isLast ? 0 : Theme.Spacing.sm)
        }
        .listRowSeparator(.hidden)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(entry.message) By \(entry.actorName).")
    }
}

#Preview("In Review") {
    NavigationStack {
        PosterDetailView(poster: MockPosterSeed.posters[1], service: MockPosterService())
    }
    .environment(AppState())
}

#Preview("Rejected") {
    NavigationStack {
        PosterDetailView(poster: MockPosterSeed.posters[3], service: MockPosterService())
    }
    .environment(AppState())
}

#Preview("Cancelled") {
    NavigationStack {
        PosterDetailView(poster: MockPosterSeed.posters[6], service: MockPosterService())
    }
    .environment(AppState())
}
