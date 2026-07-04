//
//  ForgotPasswordSheet.swift
//  convene
//
//  Password reset flow presented from the sign-in sheet.
//

import SwiftUI

struct ForgotPasswordSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    @State private var viewModel: ForgotPasswordViewModel
    @FocusState private var isEmailFocused: Bool

    init(email: String = "") {
        _viewModel = State(initialValue: ForgotPasswordViewModel(email: email))
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        NavigationStack {
            Group {
                if viewModel.didSend {
                    confirmation
                } else {
                    form
                }
            }
            .background(Color.conveneBackground)
            .navigationTitle("Reset Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .tint(Color.conveneAccent)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.Radius.xl)
        .onAppear { isEmailFocused = true }
    }

    // MARK: - Form

    private var form: some View {
        @Bindable var viewModel = viewModel

        return ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "lock.rotation")
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundStyle(Color.conveneAccent)
                        .padding(.bottom, Theme.Spacing.xs)

                    Text("Enter the email for your account and we'll send you a link to reset your password.")
                        .font(.callout)
                        .foregroundStyle(Color.conveneTextSecondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, Theme.Spacing.lg)

                FieldCard {
                    FieldRow(systemImage: "envelope", isActive: isEmailFocused) {
                        TextField("Email", text: $viewModel.email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .submitLabel(.go)
                            .focused($isEmailFocused)
                            .onSubmit(submit)
                    }
                }
                .font(.body)

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.xxxl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(
                title: "Send Reset Link",
                systemImage: "paperplane.fill",
                isLoading: viewModel.isSubmitting,
                isEnabled: viewModel.canSubmit,
                action: submit
            )
            .padding(.horizontal, Theme.Spacing.xl)
            .padding(.vertical, Theme.Spacing.md)
            .background(.ultraThinMaterial)
        }
    }

    // MARK: - Confirmation

    private var confirmation: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(Color.conveneAccent)

            VStack(spacing: Theme.Spacing.sm) {
                Text("Check your email")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.conveneTextPrimary)

                Text("We sent a password reset link to \(viewModel.email).")
                    .font(.callout)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            PrimaryButton(title: "Done", systemImage: "checkmark") { dismiss() }
                .padding(.bottom, Theme.Spacing.md)
        }
        .padding(.horizontal, Theme.Spacing.xl)
    }

    // MARK: - Actions

    private func submit() {
        guard viewModel.canSubmit else { return }
        isEmailFocused = false
        Task { await viewModel.sendReset(using: appState.authService) }
    }
}

#Preview {
    ForgotPasswordSheet(email: "you@example.com")
        .environment(AppState())
}
