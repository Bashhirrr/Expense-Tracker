//
//  Expense_TrackerApp.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData
import LocalAuthentication

@main
struct Expense_TrackerApp: App {

    @State private var appLockManager = AppLockManager.shared
    @State private var authManager    = AuthManager.shared
    @State private var dataStore      = DataStore.shared

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .withTheme()
                .environment(\.notificationManager, AppNotificationManager.shared)
                .environment(\.appLockManager, appLockManager)
                .environment(\.authManager, authManager)
                .environment(dataStore)
        }
    }
}

struct AppRootView: View {

    enum AppState { case splash, main }

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.themeManager) private var themeManager
    @Environment(\.appLockManager) private var appLockManager
    @Environment(\.authManager) private var authManager
    @Environment(DataStore.self) private var dataStore

    @State private var appState: AppState = .splash
    @State private var splashOpacity: Double = 1

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        ZStack {
            switch appState {
            case .splash:
                SplashView {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        splashOpacity = 0
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        appState = .main
                        splashOpacity = 1
                    }
                }
                .opacity(splashOpacity)
                .transition(.opacity)

            case .main:
                if authManager.isAuthenticated {
                    RootTabView()
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .opacity
                        ))
                } else {
                    LoginView()
                        .transition(.opacity)
                }
            }

            if isLocked {
                biometricLockView
                    .transition(.opacity)
            }
        }
        .modelContainer(dataStore.container)
        .animation(.easeInOut(duration: 0.4), value: appState)
        .animation(.easeInOut(duration: 0.4), value: authManager.isAuthenticated)
        .animation(.easeInOut(duration: 0.2), value: appLockManager.isUnlocked)
        .task(id: appState) {
            if appState == .main && authManager.isAuthenticated {
                await appLockManager.unlockIfNeeded()
            }
        }
        .onChange(of: authManager.isAuthenticated) { _, signedIn in
            // Signing in is itself proof of identity — don't ask for Face ID again.
            if signedIn { appLockManager.isUnlocked = true }
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .background, .inactive:
                appLockManager.lockIfNeeded()
            case .active:
                guard authManager.isAuthenticated else { return }
                Task { await appLockManager.unlockIfNeeded() }
            @unknown default:
                break
            }
        }
        .preferredColorScheme(.dark)
    }

    private var isLocked: Bool {
        appState == .main &&
        authManager.isAuthenticated &&
        appLockManager.isBiometricLockEnabled &&
        !appLockManager.isUnlocked
    }

    private var biometricLockView: some View {
        ZStack {
            theme.backgroundPrimary.ignoresSafeArea()

            VStack(spacing: 18) {
                Image(systemName: appLockManager.biometryType == .faceID ? "faceid" : "touchid")
                    .font(.system(size: 52, weight: .medium))
                    .foregroundStyle(theme.accent)

                VStack(spacing: 8) {
                    Text("Unlock SpendWise")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.textPrimary)

                    Text("Use \(appLockManager.securityLabel) to continue.")
                        .font(.subheadline)
                        .foregroundStyle(theme.textSecondary)
                }

                if let error = appLockManager.lastErrorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(theme.negative)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                Button(action: {
                    Task { await appLockManager.unlockIfNeeded() }
                }) {
                    HStack(spacing: 10) {
                        if appLockManager.isAuthenticating {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Image(systemName: "lock.open.fill")
                            Text("Unlock")
                                .fontWeight(.semibold)
                        }
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(theme.accent)
                    )
                }
                .disabled(appLockManager.isAuthenticating)
                .padding(.horizontal, 32)
            }
            .padding(28)
        }
    }
}
