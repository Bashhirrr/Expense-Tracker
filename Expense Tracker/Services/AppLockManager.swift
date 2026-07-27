//
//  AppLockManager.swift
//  Expense Tracker
//

import SwiftUI
import LocalAuthentication

@Observable
final class AppLockManager {

    static let shared = AppLockManager()

    var isBiometricLockEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isBiometricLockEnabled, forKey: Self.storageKey)
            if !isBiometricLockEnabled {
                isUnlocked = true
            }
        }
    }

    var isUnlocked: Bool
    var isAuthenticating = false
    var lastErrorMessage: String?

    private let authService: BiometricAuthService
    private static let storageKey = "biometricEnabled"

    private init(authService: BiometricAuthService = .shared) {
        let isEnabled = UserDefaults.standard.bool(forKey: Self.storageKey)
        self.authService = authService
        self.isBiometricLockEnabled = isEnabled
//        self.isBiometricLockEnabled = UserDefaults.standard.bool(forKey: Self.storageKey)
//        self.isUnlocked = !self.isBiometricLockEnabled
        self.isUnlocked = !isEnabled
    }

    var biometryType: LABiometryType { authService.biometryType }
    var isBiometryAvailable: Bool { authService.isAvailable }

    var securityLabel: String {
        switch biometryType {
        case .faceID:
            return "Face ID"
        case .touchID:
            return "Touch ID"
        default:
            return "Biometric Lock"
        }
    }

    func enableBiometricLock() async -> Bool {
        guard isBiometryAvailable else {
            lastErrorMessage = "Biometric authentication is not available on this device."
            return false
        }

        isAuthenticating = true
        let success = await authService.authenticate(reason: "Enable \(securityLabel) to protect your expense data.")
        isAuthenticating = false

        if success {
            lastErrorMessage = nil
            isBiometricLockEnabled = true
            isUnlocked = true
            return true
        }

        lastErrorMessage = "\(securityLabel) verification failed."
        isBiometricLockEnabled = false
        isUnlocked = true
        return false
    }

    func disableBiometricLock() {
        lastErrorMessage = nil
        isBiometricLockEnabled = false
        isUnlocked = true
    }

    func lockIfNeeded() {
        guard isBiometricLockEnabled else { return }
        isUnlocked = false
    }

    func unlockIfNeeded() async {
        guard isBiometricLockEnabled, !isUnlocked, !isAuthenticating else { return }

        isAuthenticating = true
        let success = await authService.authenticate(reason: "Unlock SpendWise.")
        isAuthenticating = false

        if success {
            lastErrorMessage = nil
            isUnlocked = true
        } else {
            lastErrorMessage = "Authentication failed. Try again to continue."
        }
    }
}

private struct AppLockManagerKey: EnvironmentKey {
    static let defaultValue = AppLockManager.shared
}

extension EnvironmentValues {
    var appLockManager: AppLockManager {
        get { self[AppLockManagerKey.self] }
        set { self[AppLockManagerKey.self] = newValue }
    }
}
