//
//  ThemeManager.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  ThemeManager.swift
//  Expense Tracker
//

import SwiftUI

@Observable
final class ThemeManager {

    // MARK: - Singleton
    static let shared = ThemeManager()

    // MARK: - Current theme
    var current: AppTheme {
        didSet {
            // Persist selection
            UserDefaults.standard.set(current.rawValue, forKey: "selectedTheme")
            // Switch app icon to match
            AppIconManager.apply(theme: current)
        }
    }

    // MARK: - Init
    private init() {
        let saved = UserDefaults.standard.string(forKey: "selectedTheme") ?? ""
        self.current = AppTheme(rawValue: saved) ?? .emerald
        // Ensure icon is in sync on launch (handles installs/reinstalls)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            AppIconManager.apply(theme: self.current)
        }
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

// MARK: - Convenience
extension View {
    func withTheme() -> some View {
        self.environment(\.themeManager, ThemeManager.shared)
    }
}
