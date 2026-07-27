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

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([Expense.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .withTheme()
                .environment(\.notificationManager, AppNotificationManager.shared)
                .environment(\.appLockManager, appLockManager)
        }
        .modelContainer(sharedModelContainer)
    }
}

struct AppRootView: View {

    enum AppState { case splash, main }

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.themeManager) private var themeManager
    @Environment(\.appLockManager) private var appLockManager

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
                RootTabView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .opacity
                    ))
            }

            if appState == .main && appLockManager.isBiometricLockEnabled && !appLockManager.isUnlocked {
                biometricLockView
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: appState)
        .animation(.easeInOut(duration: 0.2), value: appLockManager.isUnlocked)
        .task(id: appState) {
            if appState == .main {
                await appLockManager.unlockIfNeeded()
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .background, .inactive:
                appLockManager.lockIfNeeded()
            case .active:
                Task { await appLockManager.unlockIfNeeded() }
            @unknown default:
                break
            }
        }
        .preferredColorScheme(.dark)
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
