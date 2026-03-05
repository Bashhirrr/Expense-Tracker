//
//  AppTheme.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case emerald   = "Emerald"
    case gold      = "Gold"
    case ocean     = "Ocean"
    case midnight  = "Midnight"

    var id: String { rawValue }

    // MARK: - Background Colors
    var backgroundPrimary: Color {
        switch self {
        case .emerald:  return Color(hex: "141E15")
        case .gold:     return Color(hex: "1C1A0F")
        case .ocean:    return Color(hex: "0D1B2A")
        case .midnight: return Color(hex: "0F0F1A")
        }
    }

    var backgroundSecondary: Color {
        switch self {
        case .emerald:  return Color(hex: "1C2B1E")
        case .gold:     return Color(hex: "252111")
        case .ocean:    return Color(hex: "122234")
        case .midnight: return Color(hex: "161625")
        }
    }

    var backgroundCard: Color {
        switch self {
        case .emerald:  return Color(hex: "1F2E21")
        case .gold:     return Color(hex: "2A2614")
        case .ocean:    return Color(hex: "152840")
        case .midnight: return Color(hex: "1A1A2E")
        }
    }

    // MARK: - Accent Colors
    var accent: Color {
        switch self {
        case .emerald:  return Color(hex: "2D8034")
        case .gold:     return Color(hex: "D4A017")
        case .ocean:    return Color(hex: "0EA5E9")
        case .midnight: return Color(hex: "8B5CF6")
        }
    }

    var accentLight: Color {
        switch self {
        case .emerald:  return Color(hex: "4CAF50")
        case .gold:     return Color(hex: "F0C040")
        case .ocean:    return Color(hex: "38BDF8")
        case .midnight: return Color(hex: "A78BFA")
        }
    }

    var accentMuted: Color {
        accent.opacity(0.15)
    }

    // MARK: - Text Colors
    var textPrimary: Color   { .white }
    var textSecondary: Color { Color.white.opacity(0.6) }
    var textTertiary: Color  { Color.white.opacity(0.35) }

    // MARK: - Semantic Colors
    var positive: Color { Color(hex: "4CAF50") }
    var negative: Color { Color(hex: "FF5252") }
    var warning:  Color { Color(hex: "FFC107") }

    // MARK: - Border
    var border: Color { Color.white.opacity(0.08) }

    // MARK: - Tab Bar
    var tabBarBackground: Color { backgroundSecondary }
    var tabBarActive: Color     { accent }
    var tabBarInactive: Color   { Color.white.opacity(0.35) }

    // MARK: - Icon / Display
    var iconName: String {
        switch self {
        case .emerald:  return "leaf.fill"
        case .gold:     return "star.fill"
        case .ocean:    return "water.waves"
        case .midnight: return "moon.stars.fill"
        }
    }
}
