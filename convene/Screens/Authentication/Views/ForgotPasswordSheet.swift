//
//  ForgotPasswordSheet.swift
//  convene
//

import SwiftUI

struct ForgotPasswordSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    @State private var viewModel: ForgotPasswordViewModel
    @FocusState private var focusedField: Field?

    private enum Field {
        case email, code, password, confirmation
    }

    init(email: String = "") {
        _viewModel = State(initialValue: ForgotPasswordViewModel(email: email))
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        NavigationStack {
            Group {
                switch viewModel.step {
                case .email:
                    recoverForm
                case .reset:
                    resetForm
                case .complete:
                    confirmation
                }
            }
            .background(Color.conveneBackground)
            .navigationTitle("Reset Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(viewModel.step == .complete ? "Done" : "Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.Radius.xl)
    }

    private var recoverForm: some View {
        @Bindable var viewModel = viewModel

        return ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                flowHeader(
                    icon: "envelope.badge.shield.half.filled",
                    title: "Recover your account",
                    message: "Enter your account email. We’ll send a six-digit reset code."
                )

                FormField(label: "Email") {
                    TextField("you@example.com", text: $viewModel.email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($focusedField, equals: .email)
                }

                errorMessage
            }
            .padding(Theme.Spacing.xl)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(
                title: "Send code",
                systemImage: "paperplane.fill",
                isLoading: viewModel.isSubmitting,
                isEnabled: viewModel.canRecover
            ) {
                focusedField = nil
                Task { await viewModel.recover(using: appState.authService) }
            }
            .padding(Theme.Spacing.lg)
            .background(.bar)
        }
        .onAppear { focusedField = .email }
    }

    private var resetForm: some View {
        @Bindable var viewModel = viewModel

        return ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                flowHeader(
                    icon: "lock.rotation",
                    title: "Choose a new password",
                    message: "Enter the code sent to \(viewModel.email) and a new password."
                )

                VStack(spacing: Theme.Spacing.lg) {
                    FormField(label: "Verification code") {
                        TextField("123456", text: $viewModel.code)
                            .keyboardType(.numberPad)
                            .textContentType(.oneTimeCode)
                            .focused($focusedField, equals: .code)
                            .onChange(of: viewModel.code) { _, value in
                                viewModel.code = String(value.filter(\.isNumber).prefix(6))
                            }
                    }

                    FormField(label: "New password") {
                        SecureField("At least 8 characters", text: $viewModel.newPassword)
                            .textContentType(.newPassword)
                            .focused($focusedField, equals: .password)
                    }

                    FormField(label: "Confirm password") {
                        SecureField("Repeat new password", text: $viewModel.confirmPassword)
                            .textContentType(.newPassword)
                            .focused($focusedField, equals: .confirmation)
                    }
                }

                if !viewModel.confirmPassword.isEmpty,
                   viewModel.newPassword != viewModel.confirmPassword {
                    Label("Passwords do not match.", systemImage: "exclamationmark.circle.fill")
                        .font(.footnote)
                        .foregroundStyle(Color.googleRed)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                errorMessage
            }
            .padding(Theme.Spacing.xl)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(
                title: "Reset password",
                systemImage: "checkmark",
                isLoading: viewModel.isSubmitting,
                isEnabled: viewModel.canReset
            ) {
                focusedField = nil
                Task { await viewModel.reset(using: appState.authService) }
            }
            .padding(Theme.Spacing.lg)
            .background(.bar)
        }
        .onAppear { focusedField = .code }
    }

    private var confirmation: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(Color.googleGreen)
                .accessibilityHidden(true)

            Text("Password updated")
                .font(.title2.weight(.semibold))

            Text("You can now sign in with your new password.")
                .font(.callout)
                .foregroundStyle(Color.conveneTextSecondary)

            Spacer()

            PrimaryButton(title: "Back to sign in") { dismiss() }
        }
        .padding(Theme.Spacing.xl)
    }

    private func flowHeader(icon: String, title: String, message: String) -> some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(Color.conveneAccent)
                .accessibilityHidden(true)

            Text(title)
                .font(.title2.weight(.semibold))

            Text(message)
                .font(.callout)
                .foregroundStyle(Color.conveneTextSecondary)
                .multilineTextAlignment(.center)
        }
    }

    @ViewBuilder
    private var errorMessage: some View {
        if let errorMessage = viewModel.errorMessage {
            Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                .font(.footnote)
                .foregroundStyle(Color.googleRed)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    ForgotPasswordSheet(email: "you@example.com")
        .environment(AppState())
}
