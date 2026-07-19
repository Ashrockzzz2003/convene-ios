//
//  SignInSheet.swift
//  convene
//
//  Apple-Account-style sign-in bottom sheet: branded mark, email + password,
//  a forgot-password link, and the primary sign-in action.
//

import SwiftUI

struct SignInSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    @State private var viewModel = SignInViewModel()
    @FocusState private var focusedField: Field?

    private enum Field {
        case email
        case password
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    header

                    VStack(spacing: Theme.Spacing.md) {
                        credentialsCard
                        forgotPasswordButton
                    }

                    if let errorMessage = viewModel.errorMessage {
                        errorBanner(errorMessage)
                    }
                }
                .padding(.horizontal, Theme.Spacing.xl)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xxxl)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom) {
                signInButton
            }
            .background(Color.conveneBackground)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .tint(Color.conveneAccent)
                }
            }
        }
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.Radius.xl)
        .sheet(isPresented: $viewModel.showForgotPassword) {
            ForgotPasswordSheet(email: viewModel.email)
        }
        .sheet(item: $viewModel.pendingChallenge) { challenge in
            OTPVerificationSheet(challenge: challenge) { user in
                appState.handleSignedIn(user)
                dismiss()
            }
        }
    }

    // MARK: - Sections

    private var header: some View {
        VStack(spacing: Theme.Spacing.lg) {
            PulsingDottedLogo(diameter: 92)

            VStack(spacing: Theme.Spacing.sm) {
                Text("Sign In")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.conveneTextPrimary)

                Text("Sign in with your email and password to use \(AppInfo.name).")
                    .font(.callout)
                    .foregroundStyle(Color.conveneTextSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, Theme.Spacing.sm)
    }

    private var credentialsCard: some View {
        @Bindable var viewModel = viewModel

        return FieldCard {
            FieldRow(systemImage: "envelope", isActive: focusedField == .email) {
                TextField("Email", text: $viewModel.email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.next)
                    .focused($focusedField, equals: .email)
                    .onSubmit { focusedField = .password }
            }

            FieldDivider(inset: FieldRow<EmptyView>.textInset)

            FieldRow(systemImage: "lock", isActive: focusedField == .password) {
                SecureField("Password", text: $viewModel.password)
                    .textContentType(.password)
                    .submitLabel(.go)
                    .focused($focusedField, equals: .password)
                    .onSubmit(submit)
            }
        }
        .font(.body)
    }

    private var forgotPasswordButton: some View {
        HStack {
            Button {
                focusedField = nil
                viewModel.showForgotPassword = true
            } label: {
                Label("Forgot password?", systemImage: "questionmark.circle")
            }
            .font(.subheadline.weight(.medium))
            .tint(Color.conveneAccent)

            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: "exclamationmark.circle.fill")
            Text(message)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .font(.footnote)
        .foregroundStyle(.red)
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color.red.opacity(0.1),
            in: RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous)
        )
    }

    private var signInButton: some View {
        PrimaryButton(
            title: "Sign In",
            systemImage: "arrow.right",
            iconEdge: .trailing,
            isLoading: viewModel.isSubmitting,
            isEnabled: viewModel.canSubmit,
            action: submit
        )
        .padding(.horizontal, Theme.Spacing.xl)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.md)
        .background(.ultraThinMaterial)
    }

    // MARK: - Actions

    private func submit() {
        guard viewModel.canSubmit else { return }
        focusedField = nil

        Task {
            if let user = await viewModel.login(using: appState.authService) {
                appState.handleSignedIn(user)
                dismiss()
            }
        }
    }
}

#Preview {
    SignInSheet()
        .environment(AppState())
}
