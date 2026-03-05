//
//  LoginView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 05/03/2026.
//

//
//  LoginView.swift
//  Expense Tracker
//

import SwiftUI
import AuthenticationServices

struct LoginView: View {

    @Environment(\.themeManager) var themeManager
    @Environment(\.authManager) var authManager

    // MARK: - State
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var showSignUp = false
    @State private var emailFocused = false
    @State private var passwordFocused = false
    @State private var showPassword = false

    // Entry animation
    @State private var contentOpacity: Double = 0
    @State private var contentOffset: CGFloat = 30

    private var theme: AppTheme { themeManager.current }

    private var canSubmit: Bool {
        email.contains("@") && password.count >= 6 && !isLoading
    }

    var body: some View {
        ZStack {
            theme.backgroundPrimary.ignoresSafeArea()

            // Background accent glow
            Circle()
                .fill(theme.accent.opacity(0.08))
                .frame(width: 400, height: 400)
                .offset(x: 150, y: -200)
                .blur(radius: 60)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {

                    // MARK: Logo + Title
                    headerSection
                        .padding(.top, 60)
                        .padding(.bottom, 40)

                    // MARK: Form
                    VStack(spacing: 16) {
                        emailField
                        passwordField

                        // Forgot password
                        HStack {
                            Spacer()
                            Button("Forgot password?") { }
                                .font(.caption.weight(.medium))
                                .foregroundStyle(theme.accent)
                        }
                        .padding(.top, -6)

                        // Error message
                        if let error = errorMessage {
                            errorBanner(error)
                        }

                        // Sign In button
                        signInButton

                    }
                    .padding(.horizontal, 24)

                    // MARK: Divider
                    orDivider
                        .padding(.vertical, 28)
                        .padding(.horizontal, 24)

                    // MARK: Social buttons
                    VStack(spacing: 12) {
                        appleSignInButton
                        googleSignInButton
                        guestButton
                    }
                    .padding(.horizontal, 24)

                    // MARK: Sign Up link
                    HStack(spacing: 4) {
                        Text("Don't have an account?")
                            .font(.subheadline)
                            .foregroundStyle(theme.textSecondary)
                        Button("Sign Up") { showSignUp = true }
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(theme.accent)
                    }
                    .padding(.top, 32)
                    .padding(.bottom, 40)
                }
            }
        }
        .opacity(contentOpacity)
        .offset(y: contentOffset)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                contentOpacity = 1
                contentOffset  = 0
            }
        }
        .fullScreenCover(isPresented: $showSignUp) {
            SignUpView()
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        VStack(spacing: 16) {
            // Mini logo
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

            VStack(spacing: 6) {
                HStack(spacing: 0) {
                    Text("Spend")
                        .font(.system(size: 28, weight: .light, design: .rounded))
                        .foregroundStyle(theme.textPrimary)
                    Text("Wise")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.accent)
                }
                Text("Welcome back")
                    .font(.subheadline)
                    .foregroundStyle(theme.textSecondary)
            }
        }
    }

    // MARK: - Email Field
    private var emailField: some View {
        AuthTextField(
            placeholder: "Email address",
            text: $email,
            icon: "envelope.fill",
            keyboardType: .emailAddress,
            theme: theme
        )
    }

    // MARK: - Password Field
    private var passwordField: some View {
        AuthTextField(
            placeholder: "Password",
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
    }

    // MARK: - Sign In Button
    private var signInButton: some View {
        Button(action: signIn) {
            ZStack {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text("Sign In")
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

    // MARK: - OR Divider
    private var orDivider: some View {
        HStack(spacing: 12) {
            Rectangle()
                .fill(theme.border)
                .frame(height: 1)
            Text("or continue with")
                .font(.caption)
                .foregroundStyle(theme.textTertiary)
                .fixedSize()
            Rectangle()
                .fill(theme.border)
                .frame(height: 1)
        }
    }

    // MARK: - Apple Sign In
    private var appleSignInButton: some View {
        Button(action: mockAppleSignIn) {
            HStack(spacing: 10) {
                Image(systemName: "apple.logo")
                    .font(.system(size: 18, weight: .semibold))
                Text("Continue with Apple")
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(theme.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.backgroundCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(theme.border, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Google Sign In
    private var googleSignInButton: some View {
        Button(action: mockGoogleSignIn) {
            HStack(spacing: 10) {
                // Google G icon via text (no asset needed)
                Text("G")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "4285F4"))
                Text("Continue with Google")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.backgroundCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(theme.border, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Guest Button
    private var guestButton: some View {
        Button(action: { authManager.continueAsGuest() }) {
            HStack(spacing: 8) {
                Image(systemName: "person.fill")
                    .font(.system(size: 15))
                Text("Continue as Guest")
                    .font(.subheadline.weight(.medium))
            }
            .foregroundStyle(theme.textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(theme.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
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

    // MARK: - Actions
    private func signIn() {
        errorMessage = nil
        isLoading = true
        Task {
            do {
                try await authManager.signIn(email: email, password: password)
            } catch {
                withAnimation {
                    errorMessage = error.localizedDescription
                }
            }
            isLoading = false
        }
    }

    private func mockAppleSignIn() {
        isLoading = true
        Task {
            try? await Task.sleep(nanoseconds: 800_000_000)
            authManager.signInWithApple(name: "Apple User", email: "user@icloud.com")
            isLoading = false
        }
    }

    private func mockGoogleSignIn() {
        isLoading = true
        Task {
            try? await Task.sleep(nanoseconds: 800_000_000)
            authManager.signInWithGoogle(name: "Google User", email: "user@gmail.com")
            isLoading = false
        }
    }
}
