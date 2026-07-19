//
//  NotifyView.swift
//  convene
//
//  Canonical Notify screen — compose an announcement for a venue, event,
//  or transport scope and review the sent history. Every feature's notify
//  surface follows this same layout: Compose, Recipients, Send, Sent.
//

import SwiftUI

struct NotifyView: View {
    let scope: NotificationScope
    let title: String
    let service: NotifyService

    @State private var draft = NotificationDraft()
    @State private var records: [SentNotificationRecord] = []
    @State private var toText = ""
    @State private var ccText = ""
    @State private var isSending = false
    @State private var errorMessage: String?

    init(
        scope: NotificationScope,
        title: String,
        service: NotifyService = MockNotifyService()
    ) {
        self.scope = scope
        self.title = title
        self.service = service
    }

    var body: some View {
        Form {
            Section("Compose") {
                TextField("Subject", text: $draft.subject)
                TextField("Message", text: $draft.message, axis: .vertical)
                    .lineLimit(4...8)
            }

            Section("Recipients") {
                TextField("To (comma-separated emails)", text: $toText)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                TextField("CC (comma-separated emails)", text: $ccText)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                if case .transport = scope {
                    Toggle("Notify transport end user", isOn: $draft.notifyEndUser)
                }
            }

            if let errorMessage {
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
                        Label("Send announcement", systemImage: "paperplane.fill")
                        Spacer()
                        if isSending { ProgressView() }
                    }
                }
                .disabled(!canSend || isSending)
            }

            Section {
                if records.isEmpty {
                    ContentUnavailableView(
                        "No announcements",
                        systemImage: "envelope.open",
                        description: Text("Sent messages will appear here.")
                    )
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(records) { record in
                        NotifyHistoryRow(
                            title: record.subject,
                            message: record.message,
                            sentAt: record.sentAt,
                            sentBy: record.senderName
                        )
                    }
                }
            } header: {
                HStack {
                    Text("Sent")
                    Spacer()
                    Text("\(records.count)")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.conveneBackground)
        .navigationTitle("Notify \(title)")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
        .refreshable { await load() }
    }

    private var canSend: Bool {
        !draft.subject.trimmed.isEmpty && !draft.message.trimmed.isEmpty
    }

    private func send() async {
        isSending = true
        errorMessage = nil
        defer { isSending = false }
        draft.to = parseEmails(toText)
        draft.cc = parseEmails(ccText)
        do {
            try await service.send(draft, scope: scope, senderName: "Current user")
            draft.subject = ""
            draft.message = ""
            toText = ""
            ccText = ""
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func load() async {
        do {
            records = try await service.sentNotifications(for: scope)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func parseEmails(_ value: String) -> [String] {
        value
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter(\.isValidEmail)
    }
}

#Preview {
    NavigationStack {
        NotifyView(
            scope: .venue(MockVenueCatalog.hallId),
            title: "Main Auditorium"
        )
    }
}
