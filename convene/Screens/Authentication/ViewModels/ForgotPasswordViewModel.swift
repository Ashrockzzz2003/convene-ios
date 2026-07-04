//
//  ForgotPasswordViewModel.swift
//  convene
//
//  Drives the forgot-password sheet: email entry and the reset request.
//

import Observation
import SwiftUI

@Observable
final class ForgotPasswordViewModel {
    var email = ""
    var isSubmitting = false
    var didSend = false
    var errorMessage: String?

    init(email: String = "") {
        self.email = email
    }

    var canSubmit: Bool {
        email.isValidEmail && !isSubmitting
    }

    func sendReset(using service: AuthService) async {
        guard canSubmit else { return }

        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            try await service.sendPasswordReset(email: email)
            didSend = true
        } catch let error as AuthError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = AuthError.unknown.errorDescription
        }
    }
}
