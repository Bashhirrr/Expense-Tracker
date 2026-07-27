//
//  AppIconManager.swift
//  Expense Tracker
//

import UIKit

enum AppIconManager {

    static func iconName(for theme: AppTheme) -> String? {
        switch theme {
        case .emerald:
            return nil
        case .gold:
            return "AppIcon-Ruby"
        case .ocean:
            return "AppIcon-Sapphire"
        case .midnight:
            return "AppIcon-Amethyst"
        }
    }

    static func apply(theme: AppTheme) {
        guard UIApplication.shared.supportsAlternateIcons else { return }

        let targetIcon = iconName(for: theme)
        guard UIApplication.shared.alternateIconName != targetIcon else { return }

        UIApplication.shared.setAlternateIconName(targetIcon) { error in
            if let error {
                print("Icon switch failed: \(error.localizedDescription)")
            }
        }
    }
}
