//
//  AuthService.swift
//  convene
//
//  Abstraction over authentication so screens depend on a protocol rather than a
//  concrete networking layer. Swap `MockAuthService` for a real implementation
//  once the backend is ready.
//

import Foundation

enum AuthError: LocalizedError {
    case invalidCredentials
    case invalidOTP
    case expiredOTP
    case passwordMismatch
    case network
    case unknown

    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "The email or password you entered is incorrect."
        case .invalidOTP:
            return "That verification code is incorrect. Try 123456 in the mock app."
        case .expiredOTP:
            return "That verification code has expired. Request a new one."
        case .passwordMismatch:
            return "The passwords do not match."
        case .network:
            return "We couldn't reach Convene. Check your connection and try again."
        case .unknown:
            return "Something went wrong. Please try again."
        }
    }
}

protocol AuthService: Sendable {
    func login(email: String, password: String) async throws -> AuthLoginResult
    func verifyLoginOTP(challenge: AuthChallenge, code: String) async throws -> User
    func resendOTP(for challenge: AuthChallenge) async throws -> AuthChallenge
    func recover(email: String) async throws -> AuthChallenge
    func resetPassword(
        challenge: AuthChallenge,
        code: String,
        newPassword: String
    ) async throws
}

/// Placeholder implementation that simulates latency so the UI can be built and
/// tested end-to-end before the real backend exists.
struct MockAuthService: AuthService {
    func login(email: String, password: String) async throws -> AuthLoginResult {
        try await Task.sleep(for: .milliseconds(900))
        let normalizedEmail = email.trimmed.lowercased()

        // Use `firsttime@example.com` to preview the first-login OTP branch.
        if normalizedEmail == "firsttime@example.com" {
            return .requiresOTP(
                AuthChallenge(email: normalizedEmail, purpose: .firstLogin)
            )
        }

        return .authenticated(User(email: normalizedEmail))
    }

    func verifyLoginOTP(challenge: AuthChallenge, code: String) async throws -> User {
        try await Task.sleep(for: .milliseconds(650))
        try validate(challenge: challenge, code: code)
        return User(email: challenge.email)
    }

    func resendOTP(for challenge: AuthChallenge) async throws -> AuthChallenge {
        try await Task.sleep(for: .milliseconds(500))
        return AuthChallenge(email: challenge.email, purpose: challenge.purpose)
    }

    func recover(email: String) async throws -> AuthChallenge {
        try await Task.sleep(for: .milliseconds(800))
        return AuthChallenge(email: email.trimmed.lowercased(), purpose: .passwordReset)
    }

    func resetPassword(
        challenge: AuthChallenge,
        code: String,
        newPassword: String
    ) async throws {
        try await Task.sleep(for: .milliseconds(800))
        try validate(challenge: challenge, code: code)
        guard newPassword.count >= 8 else {
            throw AuthError.invalidCredentials
        }
    }

    private func validate(challenge: AuthChallenge, code: String) throws {
        guard challenge.expiresAt > .now else { throw AuthError.expiredOTP }
        guard code == "123456" else { throw AuthError.invalidOTP }
    }
}
