//
//  AuthManager.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 05/03/2026.
//
//  Handles three ways in:
//  • Email + password — an on-device account. The password is never stored;
//    only a salted PBKDF2-SHA256 hash, kept in the Keychain.
//  • Sign in with Apple — real AuthenticationServices flow. The credential
//    state is re-checked on every launch so revoked logins are signed out.
//  • Guest — no account, just uses the app.
//
//  Expenses are stored on the device (and in iCloud if sync is on), not per
//  account, so signing out never deletes data. Deleting an account does.
//

import SwiftUI
import AuthenticationServices
import CommonCrypto
import LocalAuthentication

// MARK: - User model

enum AuthProvider: String, Codable {
    case email, apple, guest

    var label: String {
        switch self {
        case .email: return "Email account"
        case .apple: return "Signed in with Apple"
        case .guest: return "Guest"
        }
    }
}

struct AppUser {
    let id: String
    let name: String
    let email: String
    let provider: AuthProvider

    var isGuest: Bool { provider == .guest }

    var initials: String {
        let letters = name.split(separator: " ").prefix(2).compactMap { $0.first.map(String.init) }
        let joined = letters.joined().uppercased()
        return joined.isEmpty ? "?" : joined
    }
}

// MARK: - Stored records

private struct LocalAccount: Codable {
    var name: String
    var email: String
    var salt: Data
    var passwordHash: Data
}

private struct AppleProfile: Codable {
    var userID: String
    var name: String
    var email: String
}

private struct Session: Codable {
    var provider: AuthProvider
    /// Email for `.email`, Apple user ID for `.apple`, empty for `.guest`.
    var identifier: String
}

// MARK: - AuthManager

@Observable
final class AuthManager {

    // MARK: State
    private(set) var currentUser: AppUser?
    var isAuthenticated: Bool { currentUser != nil }

    // MARK: Singleton
    static let shared = AuthManager()

    // MARK: Storage keys
    private enum Keys {
        static let localAccounts = "auth.localAccounts"   // Keychain: [email: LocalAccount]
        static let appleProfile  = "auth.appleProfile"    // Keychain: AppleProfile
        static let session       = "auth.session"         // Keychain: Session
    }

    private init() {
        restoreSession()
        observeAppleRevocation()
    }

    // MARK: - Session restore

    private func restoreSession() {
        // Clean up the old mock-auth keys from earlier builds.
        for key in ["isLoggedIn", "userName", "userEmail", "isGuest"] {
            UserDefaults.standard.removeObject(forKey: key)
        }

        guard let session = KeychainStore.value(Session.self, for: Keys.session) else { return }

        switch session.provider {
        case .guest:
            currentUser = AppUser(id: "guest", name: "Guest", email: "", provider: .guest)

        case .email:
            guard let account = localAccounts[session.identifier] else {
                clearSession()
                return
            }
            currentUser = user(from: account)

        case .apple:
            guard let profile = KeychainStore.value(AppleProfile.self, for: Keys.appleProfile),
                  profile.userID == session.identifier else {
                clearSession()
                return
            }
            currentUser = user(from: profile)
            Task { await verifyAppleCredential(userID: profile.userID) }
        }
    }

    // MARK: - Email accounts (on-device)

    private var localAccounts: [String: LocalAccount] {
        get { KeychainStore.value([String: LocalAccount].self, for: Keys.localAccounts) ?? [:] }
        set { KeychainStore.save(newValue, for: Keys.localAccounts) }
    }

    func signUp(name: String, email: String, password: String) async throws {
        let email = Self.normalize(email)
        let name  = name.trimmingCharacters(in: .whitespacesAndNewlines)

        guard Self.isValidEmail(email) else { throw AuthError.invalidEmail }
        guard password.count >= 6 else { throw AuthError.weakPassword }
        guard localAccounts[email] == nil else { throw AuthError.emailAlreadyInUse }

        let salt = Self.randomSalt()
        let hash = await Self.hashOffMain(password: password, salt: salt)

        var accounts = localAccounts
        let account = LocalAccount(name: name, email: email, salt: salt, passwordHash: hash)
        accounts[email] = account
        localAccounts = accounts

        startSession(Session(provider: .email, identifier: email), user: user(from: account))
    }

    func signIn(email: String, password: String) async throws {
        let email = Self.normalize(email)

        guard let account = localAccounts[email] else { throw AuthError.userNotFound }

        let hash = await Self.hashOffMain(password: password, salt: account.salt)
        guard Self.constantTimeEquals(hash, account.passwordHash) else {
            throw AuthError.invalidCredentials
        }

        startSession(Session(provider: .email, identifier: email), user: user(from: account))
    }

    func accountExists(email: String) -> Bool {
        localAccounts[Self.normalize(email)] != nil
    }

    /// Resets the password for an on-device account. Because there is no server
    /// to email a reset link from, the person must first prove they own this
    /// iPhone (Face ID / Touch ID / passcode).
    func resetPassword(email: String, newPassword: String) async throws {
        let email = Self.normalize(email)
        guard var account = localAccounts[email] else { throw AuthError.userNotFound }
        guard newPassword.count >= 6 else { throw AuthError.weakPassword }

        let verified = await Self.verifyDeviceOwner(
            reason: "Confirm it's you to reset the SpendWise password for \(email)."
        )
        guard verified else { throw AuthError.deviceAuthFailed }

        account.salt = Self.randomSalt()
        account.passwordHash = await Self.hashOffMain(password: newPassword, salt: account.salt)

        var accounts = localAccounts
        accounts[email] = account
        localAccounts = accounts
    }

    // MARK: - Sign in with Apple

    /// Call from `SignInWithAppleButton`'s `onRequest`.
    func configureAppleRequest(_ request: ASAuthorizationAppleIDRequest) {
        request.requestedScopes = [.fullName, .email]
    }

    /// Call from `SignInWithAppleButton`'s `onCompletion`.
    func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) throws {
        switch result {
        case .failure(let error):
            if let authError = error as? ASAuthorizationError, authError.code == .canceled {
                return // user backed out — not an error
            }
            throw AuthError.appleSignInFailed

        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
                throw AuthError.appleSignInFailed
            }

            // Apple only sends name + email the FIRST time someone signs in,
            // so keep whatever we already stored for this user.
            let existing = KeychainStore.value(AppleProfile.self, for: Keys.appleProfile)
            let sameUser = existing?.userID == credential.user

            let fullName = [credential.fullName?.givenName, credential.fullName?.familyName]
                .compactMap { $0 }
                .joined(separator: " ")

            let profile = AppleProfile(
                userID: credential.user,
                name: !fullName.isEmpty ? fullName : (sameUser ? existing!.name : "SpendWise User"),
                email: credential.email ?? (sameUser ? existing!.email : "")
            )

            KeychainStore.save(profile, for: Keys.appleProfile)
            startSession(Session(provider: .apple, identifier: profile.userID), user: user(from: profile))
        }
    }

    private func verifyAppleCredential(userID: String) async {
        let state = try? await ASAuthorizationAppleIDProvider().credentialState(forUserID: userID)
        switch state {
        case .revoked, .notFound:
            signOut()
        default:
            break // .authorized, .transferred, or offline (nil) — keep the session
        }
    }

    private func observeAppleRevocation() {
        NotificationCenter.default.addObserver(
            forName: ASAuthorizationAppleIDProvider.credentialRevokedNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard self?.currentUser?.provider == .apple else { return }
                self?.signOut()
            }
        }
    }

    // MARK: - Guest

    func continueAsGuest() {
        startSession(Session(provider: .guest, identifier: ""),
                     user: AppUser(id: "guest", name: "Guest", email: "", provider: .guest))
    }

    // MARK: - Sign out / delete

    func signOut() {
        clearSession()
    }

    /// Removes the account's credentials from this device and signs out.
    /// The caller is responsible for deleting the person's expense data.
    func deleteAccount() {
        guard let user = currentUser else { return }

        switch user.provider {
        case .email:
            var accounts = localAccounts
            accounts.removeValue(forKey: Self.normalize(user.email))
            localAccounts = accounts
        case .apple:
            KeychainStore.delete(Keys.appleProfile)
        case .guest:
            break
        }

        clearSession()
    }

    // MARK: - Helpers

    private func startSession(_ session: Session, user: AppUser) {
        KeychainStore.save(session, for: Keys.session)
        withAnimation(.easeInOut(duration: 0.4)) { currentUser = user }
    }

    private func clearSession() {
        KeychainStore.delete(Keys.session)
        withAnimation(.easeInOut(duration: 0.4)) { currentUser = nil }
    }

    private func user(from account: LocalAccount) -> AppUser {
        AppUser(id: account.email, name: account.name.isEmpty ? "SpendWise User" : account.name,
                email: account.email, provider: .email)
    }

    private func user(from profile: AppleProfile) -> AppUser {
        AppUser(id: profile.userID, name: profile.name, email: profile.email, provider: .apple)
    }

    static func normalize(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func isValidEmail(_ email: String) -> Bool {
        let parts = email.split(separator: "@")
        return parts.count == 2 && !parts[0].isEmpty && parts[1].contains(".") && !email.contains(" ")
    }

    // MARK: - Crypto

    private static func randomSalt() -> Data {
        var bytes = [UInt8](repeating: 0, count: 16)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return Data(bytes)
    }

    private static func hashOffMain(password: String, salt: Data) async -> Data {
        await Task.detached(priority: .userInitiated) {
            pbkdf2(password: password, salt: salt)
        }.value
    }

    nonisolated private static func pbkdf2(password: String, salt: Data) -> Data {
        let passwordBytes = Array(password.utf8).map { Int8(bitPattern: $0) }
        let saltBytes = [UInt8](salt)
        var derived = [UInt8](repeating: 0, count: 32)

        _ = CCKeyDerivationPBKDF(
            CCPBKDFAlgorithm(kCCPBKDF2),
            passwordBytes, passwordBytes.count,
            saltBytes, saltBytes.count,
            CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
            120_000,
            &derived, derived.count
        )
        return Data(derived)
    }

    private static func constantTimeEquals(_ a: Data, _ b: Data) -> Bool {
        guard a.count == b.count else { return false }
        return zip(a, b).reduce(UInt8(0)) { $0 | ($1.0 ^ $1.1) } == 0
    }

    private static func verifyDeviceOwner(reason: String) async -> Bool {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            return false
        }
        return (try? await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)) ?? false
    }
}

// MARK: - Auth Errors

enum AuthError: LocalizedError {
    case invalidCredentials
    case invalidEmail
    case weakPassword
    case userNotFound
    case emailAlreadyInUse
    case appleSignInFailed
    case deviceAuthFailed

    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "Incorrect password. Please try again."
        case .invalidEmail:       return "Please enter a valid email address."
        case .weakPassword:       return "Password must be at least 6 characters."
        case .userNotFound:       return "No account with that email on this device. Create one with Sign Up."
        case .emailAlreadyInUse:  return "An account with this email already exists on this device. Sign in instead."
        case .appleSignInFailed:  return "Sign in with Apple didn't complete. Please try again."
        case .deviceAuthFailed:   return "We couldn't confirm it's you. Make sure a passcode is set on this iPhone."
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
