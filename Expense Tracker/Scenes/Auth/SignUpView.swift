//
//  SignUpView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 05/03/2026.
//

import SwiftUI

struct SignUpView: View {

    @Environment(\.themeManager) var themeManager
    @Environment(\.authManager) var authManager
    @Environment(\.dismiss) var dismiss

    // MARK: - State
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    @State private var agreedToTerms = false

    // Entry animation
    @State private var contentOpacity: Double = 0
    @State private var contentOffset: CGFloat = 30

    private var theme: AppTheme { themeManager.current }

    private var passwordsMatch: Bool { password == confirmPassword }
    private var isStrongPassword: Bool { password.count >= 6 }

    private var canSubmit: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        AuthManager.isValidEmail(AuthManager.normalize(email)) &&
        isStrongPassword &&
        passwordsMatch &&
        agreedToTerms &&
        !isLoading
    }

    var body: some View {
        ZStack {
            theme.backgroundPrimary.ignoresSafeArea()

            Circle()
                .fill(theme.accent.opacity(0.07))
                .frame(width: 400, height: 400)
                .offset(x: -150, y: -200)
                .blur(radius: 60)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {

                    // MARK: Header
                    headerSection
                        .padding(.top, 20)
                        .padding(.bottom, 32)

                    // MARK: Form
                    VStack(spacing: 14) {
                        // Name
                        AuthTextField(
                            placeholder: "Full name",
                            text: $name,
                            icon: "person.fill",
                            theme: theme
                        )

                        // Email
                        AuthTextField(
                            placeholder: "Email address",
                            text: $email,
                            icon: "envelope.fill",
                            keyboardType: .emailAddress,
                            theme: theme
                        )

                        // Password
                        AuthTextField(
                            placeholder: "Password (min. 6 characters)",
                            text: $password,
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

                        // Password strength indicator
                        if !password.isEmpty {
                            passwordStrengthView
                        }

                        // Confirm password
                        AuthTextField(
                            placeholder: "Confirm password",
                            text: $confirmPassword,
                            icon: "lock.fill",
                            isSecure: !showConfirmPassword,
                            theme: theme,
                            trailingButton: {
                                Button(action: { showConfirmPassword.toggle() }) {
                                    Image(systemName: showConfirmPassword ? "eye.slash.fill" : "eye.fill")
                                        .font(.system(size: 14))
                                        .foregroundStyle(theme.textTertiary)
                                }
                            }
                        )

                        // Mismatch warning
                        if !confirmPassword.isEmpty && !passwordsMatch {
                            HStack(spacing: 6) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.caption)
                                Text("Passwords don't match")
                                    .font(.caption)
                            }
                            .foregroundStyle(theme.negative)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, 4)
                            .transition(.opacity)
                        }

                        // Terms
                        termsRow

                        // Error
                        if let error = errorMessage {
                            errorBanner(error)
                        }

                        // Create Account button
                        createAccountButton
                    }
                    .padding(.horizontal, 24)

                    // MARK: Sign In link
                    HStack(spacing: 4) {
                        Text("Already have an account?")
                            .font(.subheadline)
                            .foregroundStyle(theme.textSecondary)
                        Button("Sign In") { dismiss() }
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(theme.accent)
                    }
                    .padding(.top, 28)
                    .padding(.bottom, 40)
                }
            }
        }
        .opacity(contentOpacity)
        .offset(y: contentOffset)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.05)) {
                contentOpacity = 1
                contentOffset  = 0
            }
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 12) {
            // Back button
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(theme.textSecondary)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(theme.backgroundCard))
                }
                Spacer()
            }
            .padding(.horizontal, 24)

            ZStack {
                Circle()
                    .fill(theme.backgroundCard)
                    .frame(width: 72, height: 72)
                    .overlay(Circle().stroke(theme.accent.opacity(0.3), lineWidth: 1))
                Image(systemName: "diamond.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [theme.accentLight, theme.accent],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            VStack(spacing: 4) {
                Text("Create Account")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textPrimary)
                Text("Start tracking your spending today")
                    .font(.subheadline)
                    .foregroundStyle(theme.textSecondary)
            }
        }
    }

    // MARK: - Password Strength
    private var passwordStrengthView: some View {
        let strength = passwordStrength(password)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                ForEach(0..<4, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(i < strength.score ? strength.color : theme.backgroundSecondary)
                        .frame(height: 3)
                }
            }
            Text(strength.label)
                .font(.caption)
                .foregroundStyle(strength.color)
        }
        .padding(.horizontal, 4)
        .animation(.easeInOut(duration: 0.3), value: password)
    }

    // MARK: - Terms
    private var termsRow: some View {
        HStack(alignment: .top, spacing: 10) {
            Button(action: { withAnimation { agreedToTerms.toggle() } }) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(agreedToTerms ? theme.accent : Color.clear)
                        .frame(width: 22, height: 22)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .strokeBorder(agreedToTerms ? theme.accent : theme.border, lineWidth: 1.5)
                        )
                    if agreedToTerms {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
            }
            .buttonStyle(.plain)

            Text(termsText)
                .font(.caption)
                .foregroundStyle(theme.textSecondary)
                .tint(theme.accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var termsText: AttributedString {
        var text = AttributedString("I agree to the ")
        var terms = AttributedString("Terms of Service")
        terms.link = AppLinks.termsOfService
        terms.font = .caption.weight(.semibold)
        var privacy = AttributedString("Privacy Policy")
        privacy.link = AppLinks.privacyPolicy
        privacy.font = .caption.weight(.semibold)
        text.append(terms)
        text.append(AttributedString(" and "))
        text.append(privacy)
        return text
    }

    // MARK: - Create Account Button
    private var createAccountButton: some View {
        Button(action: signUp) {
            ZStack {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text("Create Account")
                        .font(.headline)
                        .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(canSubmit ? theme.accent : theme.accent.opacity(0.35))
            )
        }
        .disabled(!canSubmit)
        .animation(.easeInOut(duration: 0.2), value: canSubmit)
    }

    // MARK: - Error Banner
    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(theme.negative)
            Text(message)
                .font(.caption)
                .foregroundStyle(theme.negative)
            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(theme.negative.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(theme.negative.opacity(0.3), lineWidth: 1)
                )
        )
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    // MARK: - Sign Up Action
    private func signUp() {
        errorMessage = nil
        isLoading = true
        Task {
            do {
                try await authManager.signUp(
                    name: name.trimmingCharacters(in: .whitespaces),
                    email: email,
                    password: password
                )
                dismiss()
            } catch {
                withAnimation { errorMessage = error.localizedDescription }
            }
            isLoading = false
        }
    }

    // MARK: - Password strength helper
    private func passwordStrength(_ pwd: String) -> (score: Int, label: String, color: Color) {
        var score = 0
        if pwd.count >= 6  { score += 1 }
        if pwd.count >= 10 { score += 1 }
        if pwd.range(of: "[A-Z]", options: .regularExpression) != nil { score += 1 }
        if pwd.range(of: "[^A-Za-z0-9]", options: .regularExpression) != nil { score += 1 }
        switch score {
        case 1:  return (1, "Weak",   Color(hex: "FF5252"))
        case 2:  return (2, "Fair",   Color(hex: "FFC107"))
        case 3:  return (3, "Good",   Color(hex: "4CAF50"))
        case 4:  return (4, "Strong", Color(hex: "2D8034"))
        default: return (0, "",       Color.clear)
        }
    }
}
