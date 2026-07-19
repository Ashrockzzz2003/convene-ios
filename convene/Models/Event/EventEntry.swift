//
//  EventEntry.swift
//  convene
//
//  Gate entries for an event (`/event/:id/entry`) — either checked in from
//  the registered attendee list or recorded ad-hoc at the door.
//

import SwiftUI

enum EventEntryKind: String, Codable, CaseIterable, Identifiable, Hashable {
    case registered = "REGISTERED"
    case adHoc = "AD_HOC"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .registered: "Registered"
        case .adHoc: "Walk-in"
        }
    }

    var systemImage: String {
        switch self {
        case .registered: "person.crop.circle.badge.checkmark"
        case .adHoc: "person.crop.circle.badge.plus"
        }
    }

    var tint: Color {
        switch self {
        case .registered: .googleGreen
        case .adHoc: .googleYellow
        }
    }
}

/// A person on the event's registration list (may or may not have entered yet).
struct RegisteredAttendee: Identifiable, Equatable, Hashable, Codable {
    let id: UUID
    let eventId: UUID
    let name: String
    let email: String
    let organization: String?

    init(
        id: UUID = UUID(),
        eventId: UUID,
        name: String,
        email: String,
        organization: String? = nil
    ) {
        self.id = id
        self.eventId = eventId
        self.name = name
        self.email = email
        self.organization = organization
    }
}

/// A recorded entry at the event gate.
struct EventEntry: Identifiable, Equatable, Hashable, Codable {
    let id: UUID
    let eventId: UUID
    let kind: EventEntryKind
    /// Set when the entry was made from the registered attendee list.
    let registeredAttendeeId: UUID?
    var attendeeName: String
    var email: String?
    var organization: String?
    /// Optional note captured at the gate (e.g. "VIP seat", "no badge yet").
    var gateNote: String?
    let enteredBy: String
    let enteredAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        eventId: UUID,
        kind: EventEntryKind,
        registeredAttendeeId: UUID? = nil,
        attendeeName: String,
        email: String? = nil,
        organization: String? = nil,
        gateNote: String? = nil,
        enteredBy: String,
        enteredAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.eventId = eventId
        self.kind = kind
        self.registeredAttendeeId = registeredAttendeeId
        self.attendeeName = attendeeName
        self.email = email
        self.organization = organization
        self.gateNote = gateNote
        self.enteredBy = enteredBy
        self.enteredAt = enteredAt
        self.updatedAt = updatedAt
    }

    /// Two-letter initials for the avatar bubble.
    var initials: String {
        let parts = attendeeName.split(separator: " ").prefix(2)
        let letters = parts.compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }

    /// One-line secondary summary: "Acme Corp · jo@acme.com".
    var contactSummary: String? {
        let pieces = [organization, email].compactMap { $0 }.filter { !$0.isEmpty }
        return pieces.isEmpty ? nil : pieces.joined(separator: " · ")
    }
}

/// Editable payload for ad-hoc creation and entry updates.
struct EventEntryDraft: Equatable {
    var attendeeName = ""
    var email = ""
    var organization = ""
    var gateNote = ""

    init() {}

    init(from entry: EventEntry) {
        attendeeName = entry.attendeeName
        email = entry.email ?? ""
        organization = entry.organization ?? ""
        gateNote = entry.gateNote ?? ""
    }

    var trimmedName: String {
        attendeeName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isValid: Bool {
        !trimmedName.isEmpty
    }
}
