//
//  AuthManager.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 05/03/2026.
//

//
//  AuthManager.swift
//  Expense Tracker
//

import SwiftUI

// MARK: - User model
struct AppUser {
    let id: String
    let name: String
    let email: String
    let avatar: String   // initials or "guest"
    let isGuest: Bool
}

// MARK: - AuthManager
@Observable
final class AuthManager {

    // MARK: - State
    var currentUser: AppUser? = nil
    var isAuthenticated: Bool = false

    // MARK: - Singleton
    static let shared = AuthManager()

    private init() {
        restoreSession()
    }

    // MARK: - Restore session on launch
    private func restoreSession() {
        guard UserDefaults.standard.bool(forKey: "isLoggedIn") else { return }
        let name    = UserDefaults.standard.string(forKey: "userName")  ?? "User"
        let email   = UserDefaults.standard.string(forKey: "userEmail") ?? ""
        let isGuest = UserDefaults.standard.bool(forKey: "isGuest")
        currentUser     = AppUser(id: UUID().uuidString, name: name, email: email,
                                  avatar: initials(name), isGuest: isGuest)
        isAuthenticated = true
    }

    // MARK: - Email Sign Up (mock)
    func signUp(name: String, email: String, password: String) async throws {
        try await Task.sleep(nanoseconds: 1_200_000_000) // simulate network
        // Mock: any valid-looking email + password ≥ 6 chars succeeds
        guard email.contains("@"), password.count >= 6 else {
            throw AuthError.invalidCredentials
        }
        persist(name: name, email: email, isGuest: false)
    }

    // MARK: - Email Sign In (mock)
    func signIn(email: String, password: String) async throws {
        try await Task.sleep(nanoseconds: 1_000_000_000)
        guard email.contains("@"), password.count >= 6 else {
            throw AuthError.invalidCredentials
        }
        let savedEmail = UserDefaults.standard.string(forKey: "userEmail") ?? ""
        // If a previous account exists, match email; otherwise accept any
        if !savedEmail.isEmpty && savedEmail.lowercased() != email.lowercased() {
            throw AuthError.userNotFound
        }
        let name = UserDefaults.standard.string(forKey: "userName") ?? email.components(separatedBy: "@").first?.capitalized ?? "User"
        persist(name: name, email: email, isGuest: false)
    }

    // MARK: - Sign in with Apple (mock — just creates a session)
    func signInWithApple(name: String, email: String) {
        persist(name: name, email: email, isGuest: false)
    }

    // MARK: - Google Sign-In (mock)
    func signInWithGoogle(name: String, email: String) {
        persist(name: name, email: email, isGuest: false)
    }

    // MARK: - Continue as Guest
    func continueAsGuest() {
        persist(name: "Guest", email: "", isGuest: true)
    }

    // MARK: - Sign Out
    func signOut() {
        UserDefaults.standard.set(false, forKey: "isLoggedIn")
        currentUser     = nil
        isAuthenticated = false
    }

    // MARK: - Helpers
    private func persist(name: String, email: String, isGuest: Bool) {
        UserDefaults.standard.set(true,    forKey: "isLoggedIn")
        UserDefaults.standard.set(name,    forKey: "userName")
        UserDefaults.standard.set(email,   forKey: "userEmail")
        UserDefaults.standard.set(isGuest, forKey: "isGuest")
        currentUser     = AppUser(id: UUID().uuidString, name: name, email: email,
                                  avatar: initials(name), isGuest: isGuest)
        isAuthenticated = true
    }

    private func initials(_ name: String) -> String {
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first.map { String($0) } }
        return letters.joined().uppercased()
    }
}

// MARK: - Auth Errors
enum AuthError: LocalizedError {
    case invalidCredentials
    case userNotFound
    case emailAlreadyInUse
    case networkError

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "Invalid email or password. Please check and try again."
        case .userNotFound:       return "No account found with that email address."
        case .emailAlreadyInUse:  return "An account with this email already exists."
        case .networkError:       return "Connection error. Please try again."
        }
    }
}

// MARK: - Environment key
private struct AuthManagerKey: EnvironmentKey {
    static let defaultValue = AuthManager.shared
}

extension EnvironmentValues {
    var authManager: AuthManager {
        get { self[AuthManagerKey.self] }
        set { self[AuthManagerKey.self] = newValue }
    }
}
