//
//  TransportNotification.swift
//  convene
//
//  POST /notifications/transport row shape — sent history for a cab task.
//

import Foundation

/// A notification already sent for a transport task (GET /notifications?taskId=…).
nonisolated struct TransportNotification: Identifiable, Equatable, Sendable {
    let id: UUID
    let taskId: UUID
    let audience: TransportNotifyAudience
    let message: String
    /// Display label of the sender (desk / staff member).
    let sentBy: String
    let sentAt: Date
}

/// POST /notifications/transport body.
nonisolated struct SendTransportNotificationBody: Equatable, Sendable {
    let taskId: UUID
    let audience: TransportNotifyAudience
    let message: String
}
