//
//  NotificationMessage.swift
//  convene
//

import Foundation

nonisolated enum NotificationScope: Hashable, Codable, Sendable {
    case venue(UUID)
    case event(UUID)
    case transport(UUID)

    var id: UUID {
        switch self {
        case .venue(let id), .event(let id), .transport(let id): id
        }
    }
}

nonisolated struct NotificationDraft: Equatable, Sendable {
    var subject = ""
    var message = ""
    var to: [String] = []
    var cc: [String] = []
    var notifyEndUser = true
}

nonisolated struct SentNotificationRecord: Identifiable, Hashable, Sendable {
    let id: UUID
    let scope: NotificationScope
    let subject: String
    let message: String
    let to: [String]
    let cc: [String]
    let sentAt: Date
    let senderName: String
}
