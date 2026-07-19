//
//  SignInViewModel.swift
//  convene
//
//  Drives the sign-in bottom sheet: input state, validation, and the async
//  sign-in request.
//

import Observation
import SwiftUI

@Observable
final class SignInViewModel {
    var email = ""
    var password = ""

    var isSubmitting = false
    var errorMessage: String?
    var showForgotPassword = false
    var pendingChallenge: AuthChallenge?

    var canSubmit: Bool {
        email.isValidEmail && !password.isEmpty && !isSubmitting
    }

    /// Performs login and returns a user only when no OTP challenge is required.
    func login(using service: AuthService) async -> User? {
        guard canSubmit else { return nil }

        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            switch try await service.login(email: email, password: password) {
            case .authenticated(let user):
                return user
            case .requiresOTP(let challenge):
                pendingChallenge = challenge
            }
        } catch let error as AuthError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = AuthError.unknown.errorDescription
        }
        return nil
    }
}
