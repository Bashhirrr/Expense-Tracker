//
//  ThemeManager.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

import SwiftUI

@Observable
final class ThemeManager {

    // MARK: - Singleton
    static let shared = ThemeManager()

    // MARK: - Published
    var current: AppTheme {
        didSet {
            UserDefaults.standard.set(current.rawValue, forKey: "selectedTheme")
        }
    }

    // MARK: - Init
    private init() {
        let saved = UserDefaults.standard.string(forKey: "selectedTheme") ?? ""
        self.current = AppTheme(rawValue: saved) ?? .emerald
    }
}

// MARK: - Environment Key
private struct ThemeManagerKey: EnvironmentKey {
    static let defaultValue = ThemeManager.shared
}

extension EnvironmentValues {
    var themeManager: ThemeManager {
        get { self[ThemeManagerKey.self] }
        set { self[ThemeManagerKey.self] = newValue }
    }
}

// MARK: - Convenience shorthand via environment
extension View {
    /// Inject ThemeManager into the environment
    func withTheme() -> some View {
        self.environment(\.themeManager, ThemeManager.shared)
    }
}
