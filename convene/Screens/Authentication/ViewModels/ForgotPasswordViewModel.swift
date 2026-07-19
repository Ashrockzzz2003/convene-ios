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
    enum Step {
        case email
        case reset
        case complete
    }

    var email = ""
    var code = ""
    var newPassword = ""
    var confirmPassword = ""
    var isSubmitting = false
    var errorMessage: String?
    var step: Step = .email
    private(set) var challenge: AuthChallenge?

    init(email: String = "") {
        self.email = email
    }

    var canRecover: Bool {
        email.isValidEmail && !isSubmitting
    }

    var canReset: Bool {
        code.count == 6
            && newPassword.count >= 8
            && newPassword == confirmPassword
            && !isSubmitting
    }

    func recover(using service: AuthService) async {
        guard canRecover else { return }

        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            challenge = try await service.recover(email: email)
            step = .reset
        } catch let error as AuthError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = AuthError.unknown.errorDescription
        }
    }

    func reset(using service: AuthService) async {
        guard canReset, let challenge else { return }

        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            try await service.resetPassword(
                challenge: challenge,
                code: code,
                newPassword: newPassword
            )
            step = .complete
        } catch let error as AuthError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = AuthError.unknown.errorDescription
        }
    }
}
