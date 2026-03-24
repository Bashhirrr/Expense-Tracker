//
//  AppIconManager.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 06/03/2026.
//


//
//  AppIconManager.swift
//  Expense Tracker
//
//  Switches the app icon automatically when the theme changes.
//  Each theme maps to an alternate icon set registered in Info.plist.
//
//  Icon name mapping:
//    Emerald   → nil              (primary/default icon, no alternate name)
//    Gold      → "AppIcon-Ruby"   (warm red tones match gold warmth)
//    Ocean     → "AppIcon-Sapphire"
//    Midnight  → "AppIcon-Amethyst"
//

import UIKit

enum AppIconManager {

    // MARK: - Icon name per theme
    // nil = revert to the default primary icon (Emerald / AppIcon)
    static func iconName(for theme: AppTheme) -> String? {
        switch theme {
        case .emerald:  return nil                  // default AppIcon
        case .gold:     return "AppIcon-Ruby"
        case .ocean:    return "AppIcon-Sapphire"
        case .midnight: return "AppIcon-Amethyst"
        }
    }

    // MARK: - Switch icon
    static func apply(theme: AppTheme) {
        guard UIApplication.shared.supportsAlternateIcons else { return }

        let target = iconName(for: theme)
        let current = UIApplication.shared.alternateIconName

        // No-op if already correct
        guard current != target else { return }

        UIApplication.shared.setAlternateIconName(target) { error in
            if let error {
                print("⚠️ Icon switch failed: \(error.localizedDescription)")
            } else {
                print("✅ Icon switched to: \(target ?? "default (Emerald)")")
                print(Bundle.main.paths(forResourcesOfType: "png", inDirectory: nil))
            }
        }
    }
}
