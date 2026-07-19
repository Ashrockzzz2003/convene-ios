//
//  OTPViewModel.swift
//  convene
//

import Observation

@Observable
@MainActor
final class OTPViewModel {
    var challenge: AuthChallenge
    var code = ""
    var isSubmitting = false
    var isResending = false
    var errorMessage: String?

    init(challenge: AuthChallenge) {
        self.challenge = challenge
    }

    var canSubmit: Bool {
        code.count == 6 && code.allSatisfy(\.isNumber) && !isSubmitting
    }

    func verify(using service: AuthService) async -> User? {
        guard canSubmit else { return nil }
        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            return try await service.verifyLoginOTP(challenge: challenge, code: code)
        } catch let error as AuthError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = AuthError.unknown.errorDescription
        }
        return nil
    }

    func resend(using service: AuthService) async {
        isResending = true
        errorMessage = nil
        defer { isResending = false }

        do {
            challenge = try await service.resendOTP(for: challenge)
            code = ""
        } catch let error as AuthError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = AuthError.unknown.errorDescription
        }
    }
}
