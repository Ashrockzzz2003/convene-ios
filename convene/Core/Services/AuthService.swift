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
    case network
    case unknown

    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "The email or password you entered is incorrect."
        case .network:
            return "We couldn't reach Convene. Check your connection and try again."
        case .unknown:
            return "Something went wrong. Please try again."
        }
    }
}

protocol AuthService: Sendable {
    func signIn(email: String, password: String) async throws -> User
    func sendPasswordReset(email: String) async throws
}

/// Placeholder implementation that simulates latency so the UI can be built and
/// tested end-to-end before the real backend exists.
struct MockAuthService: AuthService {
    func signIn(email: String, password: String) async throws -> User {
        try await Task.sleep(for: .milliseconds(900))
        return User(email: email.trimmed.lowercased())
    }

    func sendPasswordReset(email: String) async throws {
        try await Task.sleep(for: .milliseconds(800))
    }
}
