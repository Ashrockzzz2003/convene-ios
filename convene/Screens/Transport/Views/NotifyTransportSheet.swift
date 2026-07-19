//
//  NotifyTransportSheet.swift
//  convene
//
//  Compose a notification for a transport task — pick the audience
//  (end user or involved staff), send, and review the sent history.
//

import SwiftUI

struct NotifyTransportSheet: View {
    let task: StaffAllotmentTask
    let notifications: [TransportNotification]
    /// Returns true on success.
    let onSend: (TransportNotifyAudience, String) async -> Bool

    @Environment(\.dismiss) private var dismiss
    @State private var audience: TransportNotifyAudience = .endUser
    @State private var message = ""
    @State private var isSending = false
    @State private var errorMessage: String?
    @State private var sentConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    FormSectionCard(title: "Compose") {
                        FormField(label: "Send to") {
                            Picker("Send to", selection: $audience) {
                                ForEach(TransportNotifyAudience.allCases) { audience in
                                    Text(audience.displayName).tag(audience)
                                }
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                        }

                        FormField(label: "Message") {
                            TextField(
                                "Cab is at the pickup point, driver details, delays…",
                                text: $message,
                                axis: .vertical
                            )
                            .lineLimit(3...6)
                        }
                    }

                    if sentConfirmation {
                        Label("Notification sent.", systemImage: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(Color.googleGreen)
                    } else if let errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(Color.googleRed)
                    }

                    history
                }
                .padding(Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.xxxl)
            }
            .background(Color.conveneBackground)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 0) {
                    Divider()
                    PrimaryButton(
                        title: "Send notification",
                        systemImage: "paperplane.fill",
                        isLoading: isSending,
                        isEnabled: !message.trimmed.isEmpty
                    ) {
                        Task { await send() }
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.vertical, Theme.Spacing.md)
                }
                .background(.bar)
            }
            .navigationTitle("Notify")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .tint(Color.conveneAccent)
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.xl)
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Sent history")
                .font(.headline)
                .foregroundStyle(Color.conveneTextPrimary)

            if notifications.isEmpty && !sentConfirmation {
                Text("Nothing sent for \(task.title) yet.")
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextTertiary)
            } else {
                ForEach(notifications) { notification in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack {
                            Label(
                                notification.audience.displayName,
                                systemImage: notification.audience.systemImage
                            )
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.conveneAccent)

                            Spacer()

                            Text(notification.sentAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(Color.conveneTextTertiary)
                        }

                        Text(notification.message)
                            .font(.subheadline)
                            .foregroundStyle(Color.conveneTextPrimary)
                    }
                    .padding(Theme.Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .conveneFormSurface(cornerRadius: Theme.Radius.md)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private func send() async {
        isSending = true
        errorMessage = nil
        sentConfirmation = false
        defer { isSending = false }

        if await onSend(audience, message.trimmed) {
            message = ""
            sentConfirmation = true
        } else {
            errorMessage = "Couldn't send the notification. Try again."
        }
    }
}

#Preview {
    NotifyTransportSheet(
        task: StaffAllotmentTask(
            id: UUID(uuidString: "C1000002-0000-4000-8000-000000000002")!,
            title: "Cab request — Ravi K.",
            desc: nil,
            statusUpdatesSummary: "Driver en route",
            vertical: .transport,
            isOffline: true,
            startTime: .now,
            endTime: nil,
            selfServeMeta: nil,
            fleetMeta: nil,
            status: .ongoing,
            assigneeUserId: nil,
            createdAt: .now,
            updatedAt: .now,
            transportStatus: .allotted
        ),
        notifications: [
            TransportNotification(
                id: UUID(uuidString: "D1000001-0000-4000-8000-000000000001")!,
                taskId: UUID(uuidString: "C1000002-0000-4000-8000-000000000002")!,
                audience: .endUser,
                message: "Your cab is on the way.",
                sentBy: "Transport desk",
                sentAt: .now
            )
        ],
        onSend: { _, _ in true }
    )
    .environment(AppState())
}
