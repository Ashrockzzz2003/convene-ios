//
//  NotifyTransportSheet.swift
//  convene
//
//  Compose a notification for a transport task — pick the audience
//  (end user or involved staff), send, and review the sent history.
//  Mirrors the canonical NotifyView layout: Compose, Send, Sent.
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
            Form {
                Section("Compose") {
                    Picker("Send to", selection: $audience) {
                        ForEach(TransportNotifyAudience.allCases) { audience in
                            Text(audience.displayName).tag(audience)
                        }
                    }
                    .pickerStyle(.segmented)

                    TextField(
                        "Cab is at the pickup point, driver details, delays…",
                        text: $message,
                        axis: .vertical
                    )
                    .lineLimit(4...8)
                }

                if sentConfirmation {
                    Section {
                        Label("Notification sent.", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(Color.googleGreen)
                    }
                } else if let errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(Color.googleRed)
                    }
                }

                Section {
                    Button {
                        Task { await send() }
                    } label: {
                        HStack {
                            Label("Send notification", systemImage: "paperplane.fill")
                            Spacer()
                            if isSending { ProgressView() }
                        }
                    }
                    .disabled(message.trimmed.isEmpty || isSending)
                }

                Section {
                    if notifications.isEmpty {
                        ContentUnavailableView(
                            "No notifications",
                            systemImage: "envelope.open",
                            description: Text("Nothing sent for \(task.title) yet.")
                        )
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(notifications) { notification in
                            NotifyHistoryRow(
                                title: notification.audience.displayName,
                                message: notification.message,
                                sentAt: notification.sentAt,
                                sentBy: notification.sentBy
                            )
                        }
                    }
                } header: {
                    HStack {
                        Text("Sent")
                        Spacer()
                        Text("\(notifications.count)")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.conveneBackground)
            .navigationTitle("Notify \(task.title)")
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
