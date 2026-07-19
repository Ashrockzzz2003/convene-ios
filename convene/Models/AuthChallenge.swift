//
//  AuthChallenge.swift
//  convene
//

import Foundation

struct AuthChallenge: Identifiable, Equatable, Sendable {
    let id: UUID
    let email: String
    let expiresAt: Date
    let purpose: Purpose

    enum Purpose: String, Equatable, Sendable {
        case firstLogin
        case passwordReset
    }

    init(
        id: UUID = UUID(),
        email: String,
        expiresAt: Date = .now.addingTimeInterval(600),
        purpose: Purpose
    ) {
        self.id = id
        self.email = email
        self.expiresAt = expiresAt
        self.purpose = purpose
    }
}

enum AuthLoginResult: Equatable, Sendable {
    case authenticated(User)
    case requiresOTP(AuthChallenge)
}
