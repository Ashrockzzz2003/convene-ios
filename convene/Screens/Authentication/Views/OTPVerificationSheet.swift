//
//  OTPVerificationSheet.swift
//  convene
//

import SwiftUI

struct OTPVerificationSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    @State private var viewModel: OTPViewModel
    @FocusState private var isCodeFocused: Bool

    let onVerified: (User) -> Void

    init(challenge: AuthChallenge, onVerified: @escaping (User) -> Void) {
        _viewModel = State(initialValue: OTPViewModel(challenge: challenge))
        self.onVerified = onVerified
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(Color.conveneAccent)
                        .accessibilityHidden(true)

                    VStack(spacing: Theme.Spacing.sm) {
                        Text("Verify your account")
                            .font(.title2.weight(.semibold))

                        Text("Enter the six-digit code sent to \(viewModel.challenge.email).")
                            .font(.callout)
                            .foregroundStyle(Color.conveneTextSecondary)
                            .multilineTextAlignment(.center)
                    }

                    FormField(label: "Verification code") {
                        TextField("123456", text: $viewModel.code)
                            .keyboardType(.numberPad)
                            .textContentType(.oneTimeCode)
                            .multilineTextAlignment(.center)
                            .font(.title2.monospacedDigit().weight(.semibold))
                            .focused($isCodeFocused)
                            .onChange(of: viewModel.code) { _, newValue in
                                viewModel.code = String(newValue.filter(\.isNumber).prefix(6))
                            }
                    }

                    if let errorMessage = viewModel.errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                            .font(.footnote)
                            .foregroundStyle(Color.googleRed)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Button {
                        Task { await viewModel.resend(using: appState.authService) }
                    } label: {
                        if viewModel.isResending {
                            ProgressView()
                        } else {
                            Text("Send a new code")
                        }
                    }
                    .font(.subheadline.weight(.medium))
                    .disabled(viewModel.isResending)
                }
                .padding(Theme.Spacing.xl)
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(
                    title: "Verify",
                    systemImage: "checkmark",
                    isLoading: viewModel.isSubmitting,
                    isEnabled: viewModel.canSubmit
                ) {
                    Task {
                        if let user = await viewModel.verify(using: appState.authService) {
                            onVerified(user)
                            dismiss()
                        }
                    }
                }
                .padding(Theme.Spacing.lg)
                .background(.bar)
            }
            .background(Color.conveneBackground)
            .navigationTitle("One-time code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .onAppear { isCodeFocused = true }
    }
}

#Preview {
    OTPVerificationSheet(
        challenge: AuthChallenge(
            email: "firsttime@example.com",
            purpose: .firstLogin
        ),
        onVerified: { _ in }
    )
    .environment(AppState())
}
