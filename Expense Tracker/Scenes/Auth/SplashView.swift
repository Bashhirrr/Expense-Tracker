//
//  SplashView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 05/03/2026.
//

//
//  SplashView.swift
//  Expense Tracker
//

import SwiftUI

struct SplashView: View {

    @Environment(\.themeManager) var themeManager
    var onFinished: () -> Void

    // MARK: - Animation state
    @State private var logoScale: CGFloat    = 0.3
    @State private var logoOpacity: Double   = 0
    @State private var logoRotation: Double  = -30
    @State private var nameOpacity: Double   = 0
    @State private var nameOffset: CGFloat   = 20
    @State private var taglineOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var badgeOpacity: Double  = 0
    @State private var progressValue: CGFloat = 0
    @State private var shimmerOffset: CGFloat = -200

    private var theme: AppTheme { themeManager.current }

    // Loading messages that cycle
    private let messages = [
        "Securely loading your finances...",
        "Preparing your dashboard...",
        "Almost ready..."
    ]
    @State private var messageIndex = 0

    var body: some View {
        ZStack {
            // Background
            theme.backgroundPrimary.ignoresSafeArea()

            // Subtle radial glow behind logo
            Circle()
                .fill(
                    RadialGradient(
                        colors: [theme.accent.opacity(0.18), Color.clear],
                        center: .center,
                        startRadius: 10,
                        endRadius: 180
                    )
                )
                .frame(width: 360, height: 360)
                .opacity(logoOpacity)

            VStack(spacing: 0) {
                Spacer()

                // MARK: Logo
                logoMark
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)
                    .rotationEffect(.degrees(logoRotation))

                Spacer().frame(height: 32)

                // MARK: App Name
                HStack(spacing: 0) {
                    Text("Spend")
                        .font(.system(size: 38, weight: .light, design: .rounded))
                        .foregroundStyle(theme.textPrimary)
                    Text("Wise")
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.accent)
                }
                .opacity(nameOpacity)
                .offset(y: nameOffset)

                Spacer().frame(height: 8)

                // MARK: Tagline
                Text("ELEVATED FINANCE")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(theme.textTertiary)
                    .kerning(4)
                    .opacity(taglineOpacity)

                Spacer()

                // MARK: Loading section
                VStack(spacing: 16) {
                    // Loading message
                    Text(messages[messageIndex])
                        .font(.subheadline)
                        .foregroundStyle(theme.textSecondary)
                        .id(messageIndex)
                        .transition(.opacity)
                        .animation(.easeInOut(duration: 0.4), value: messageIndex)
                        .opacity(subtitleOpacity)

                    // Progress bar
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(theme.backgroundCard)
                            .frame(width: 160, height: 3)

                        RoundedRectangle(cornerRadius: 3)
                            .fill(theme.accent)
                            .frame(width: 160 * progressValue, height: 3)
                            .overlay(
                                // Shimmer sweep
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(
                                        LinearGradient(
                                            colors: [.clear, .white.opacity(0.6), .clear],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .offset(x: shimmerOffset)
                                    .clipped()
                            )
                            .clipped()
                    }
                    .opacity(subtitleOpacity)

                    // Encrypted badge
                    HStack(spacing: 6) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 10))
                        Text("ENCRYPTED")
                            .font(.system(size: 10, weight: .semibold))
                            .kerning(2)
                    }
                    .foregroundStyle(theme.textTertiary)
                    .opacity(badgeOpacity)
                }
                .padding(.bottom, 60)
            }
        }
        .onAppear { runAnimation() }
    }

    // MARK: - Logo Mark (diamond shape matching Figma)
    private var logoMark: some View {
        ZStack {
            // Outer glow ring
            Circle()
                .stroke(theme.accent.opacity(0.2), lineWidth: 1)
                .frame(width: 110, height: 110)

            Circle()
                .fill(theme.backgroundCard)
                .frame(width: 100, height: 100)
                .overlay(
                    Circle()
                        .stroke(theme.accent.opacity(0.3), lineWidth: 1)
                )

            // Diamond icon
            Image(systemName: "diamond.fill")
                .font(.system(size: 44))
                .foregroundStyle(
                    LinearGradient(
                        colors: [theme.accentLight, theme.accent],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }

    // MARK: - Animation sequence
    private func runAnimation() {
        // 1. Logo pops in
        withAnimation(.spring(response: 0.7, dampingFraction: 0.6).delay(0.1)) {
            logoScale    = 1.0
            logoOpacity  = 1.0
            logoRotation = 0
        }

        // 2. Name slides up
        withAnimation(.spring(response: 0.6, dampingFraction: 0.75).delay(0.55)) {
            nameOpacity = 1
            nameOffset  = 0
        }

        // 3. Tagline fades in
        withAnimation(.easeOut(duration: 0.5).delay(0.85)) {
            taglineOpacity = 1
        }

        // 4. Loading UI appears
        withAnimation(.easeOut(duration: 0.4).delay(1.1)) {
            subtitleOpacity = 1
            badgeOpacity    = 1
        }

        // 5. Progress bar fills
        withAnimation(.easeInOut(duration: 1.8).delay(1.2)) {
            progressValue = 1.0
        }

        // 6. Shimmer sweep
        withAnimation(.linear(duration: 1.4).delay(1.3)) {
            shimmerOffset = 200
        }

        // 7. Cycle loading message
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { messageIndex = 1 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            withAnimation { messageIndex = 2 }
        }

        // 8. Finish — transition to auth
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
            onFinished()
        }
    }
}

#Preview {
    SplashView(onFinished: {})
        .withTheme()
}
