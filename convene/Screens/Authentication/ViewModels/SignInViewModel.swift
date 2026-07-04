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

    var canSubmit: Bool {
        email.isValidEmail && !password.isEmpty && !isSubmitting
    }

    /// Performs sign-in. Returns the authenticated `User` on success, or `nil`.
    func signIn(using service: AuthService) async -> User? {
        guard canSubmit else { return nil }

        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            return try await service.signIn(email: email, password: password)
        } catch let error as AuthError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = AuthError.unknown.errorDescription
        }
        return nil
    }
}
