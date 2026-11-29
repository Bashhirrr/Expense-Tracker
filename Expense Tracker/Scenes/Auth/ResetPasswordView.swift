//
//  ResetPasswordView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 25/11/2026.
//
//  SpendWise accounts live on the device, so there's no reset email.
//  Instead the person confirms they own the iPhone (Face ID / passcode)
//  and picks a new password.
//

import SwiftUI

struct ResetPasswordView: View {

    @Environment(\.themeManager) var themeManager
    @Environment(\.authManager) var authManager
    @Environment(\.dismiss) var dismiss

    @State private var email: String
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var showPassword = false
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var didReset = false

    init(prefilledEmail: String = "") {
        _email = State(initialValue: prefilledEmail)
    }

    private var theme: AppTheme { themeManager.current }

    private var canSubmit: Bool {
        AuthManager.isValidEmail(AuthManager.normalize(email)) &&
        newPassword.count >= 6 &&
        newPassword == confirmPassword &&
        !isLoading
    }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.backgroundPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        VStack(spacing: 10) {
                            Image(systemName: didReset ? "checkmark.shield.fill" : "lock.rotation")
                                .font(.system(size: 40, weight: .medium))
                                .foregroundStyle(didReset ? theme.positive : theme.accent)
                                .contentTransition(.symbolEffect(.replace))

                            Text(didReset ? "Password updated" : "Reset your password")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundStyle(theme.textPrimary)

                            Text(didReset
                                 ? "You can now sign in with your new password."
                                 : "Your SpendWise account is stored on this iPhone. Confirm it's you with Face ID or your passcode, then choose a new password.")
                                .font(.subheadline)
                                .foregroundStyle(theme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 24)
                        .padding(.bottom, 8)

                        if !didReset {
                            AuthTextField(
                                placeholder: "Email address",
                                text: $email,
                                icon: "envelope.fill",
                                keyboardType: .emailAddress,
                                theme: theme
                            )

                            AuthTextField(
                                placeholder: "New password (min. 6 characters)",
                                text: $newPassword,
                                icon: "lock.fill",
                                isSecure: !showPassword,
                                theme: theme,
                                trailingButton: {
                                    Button(action: { showPassword.toggle() }) {
                                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                            .font(.system(size: 14))
                                            .foregroundStyle(theme.textTertiary)
                                    }
                                }
                            )

                            AuthTextField(
                                placeholder: "Confirm new password",
                                text: $confirmPassword,
                                icon: "lock.fill",
                                isSecure: !showPassword,
                                theme: theme
                            )

                            if !confirmPassword.isEmpty && newPassword != confirmPassword {
                                Text("Passwords don't match")
                                    .font(.caption)
                                    .foregroundStyle(theme.negative)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }

                            if let errorMessage {
                                Text(errorMessage)
                                    .font(.caption)
                                    .foregroundStyle(theme.negative)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(theme.negative.opacity(0.1))
                                    )
                            }
                        }

                        Button(action: {
                            if didReset { dismiss() } else { resetPassword() }
                        }) {
                            ZStack {
                                if isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    Text(didReset ? "Back to Sign In" : "Reset Password")
                                        .font(.headline)
                                        .foregroundStyle(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(didReset || canSubmit ? theme.accent : theme.accent.opacity(0.35))
                            )
                        }
                        .disabled(!didReset && !canSubmit)
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, 24)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(theme.textSecondary)
                }
            }
        }
        .presentationDetents([.large])
        .preferredColorScheme(.dark)
    }

    private func resetPassword() {
        errorMessage = nil
        isLoading = true
        Task {
            do {
                try await authManager.resetPassword(email: email, newPassword: newPassword)
                withAnimation { didReset = true }
            } catch {
                withAnimation { errorMessage = error.localizedDescription }
            }
            isLoading = false
        }
    }
}

#Preview {
    ResetPasswordView(prefilledEmail: "dami@example.com")
        .withTheme()
}
