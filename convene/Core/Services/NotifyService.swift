//
//  NotifyService.swift
//  convene
//

import Foundation

protocol NotifyService: Sendable {
    func sentNotifications(for scope: NotificationScope) async throws -> [SentNotificationRecord]
    func send(
        _ draft: NotificationDraft,
        scope: NotificationScope,
        senderName: String
    ) async throws
}

enum NotifyServiceError: LocalizedError {
    case emptyMessage

    var errorDescription: String? {
        "Enter a subject and message before sending."
    }
}

actor MockNotifyService: NotifyService {
    private var records: [SentNotificationRecord] = []

    func sentNotifications(for scope: NotificationScope) async throws -> [SentNotificationRecord] {
        try await Task.sleep(for: .milliseconds(140))
        return records
            .filter { $0.scope == scope }
            .sorted { $0.sentAt > $1.sentAt }
    }

    func send(
        _ draft: NotificationDraft,
        scope: NotificationScope,
        senderName: String
    ) async throws {
        try await Task.sleep(for: .milliseconds(300))
        guard !draft.subject.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !draft.message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw NotifyServiceError.emptyMessage
        }
        records.append(
            SentNotificationRecord(
                id: UUID(),
                scope: scope,
                subject: draft.subject.trimmingCharacters(in: .whitespacesAndNewlines),
                message: draft.message.trimmingCharacters(in: .whitespacesAndNewlines),
                to: draft.to,
                cc: draft.cc,
                sentAt: .now,
                senderName: senderName
            )
        )
    }
}
