//
//  Category.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  Category.swift
//  Expense Tracker
//

import SwiftUI

enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    case food          = "Food & Drink"
    case transport     = "Transport"
    case shopping      = "Shopping"
    case housing       = "Housing"
    case entertainment = "Entertainment"
    case health        = "Health"
    case education     = "Education"
    case travel        = "Travel"
    case subscriptions = "Subscriptions"
    case other         = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .food:          return "fork.knife"
        case .transport:     return "car.fill"
        case .shopping:      return "bag.fill"
        case .housing:       return "house.fill"
        case .entertainment: return "tv.fill"
        case .health:        return "heart.fill"
        case .education:     return "book.fill"
        case .travel:        return "airplane"
        case .subscriptions: return "repeat"
        case .other:         return "ellipsis.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .food:          return Color(hex: "FF6B35")
        case .transport:     return Color(hex: "4A90D9")
        case .shopping:      return Color(hex: "9B59B6")
        case .housing:       return Color(hex: "2ECC71")
        case .entertainment: return Color(hex: "E74C3C")
        case .health:        return Color(hex: "E91E63")
        case .education:     return Color(hex: "00BCD4")
        case .travel:        return Color(hex: "FF9800")
        case .subscriptions: return Color(hex: "607D8B")
        case .other:         return Color(hex: "795548")
        }
    }
}
