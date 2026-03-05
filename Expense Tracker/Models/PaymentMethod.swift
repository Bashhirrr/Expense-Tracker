//
//  PaymentMethod.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  PaymentMethod.swift
//  Expense Tracker
//

import SwiftUI

enum PaymentMethod: String, Codable, CaseIterable, Identifiable {
    case cash     = "Cash"
    case card     = "Card"
    case transfer = "Transfer"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .cash:     return "banknote"
        case .card:     return "creditcard.fill"
        case .transfer: return "arrow.left.arrow.right"
        }
    }

    var color: Color {
        switch self {
        case .cash:     return Color(hex: "4CAF50")
        case .card:     return Color(hex: "2196F3")
        case .transfer: return Color(hex: "FF9800")
        }
    }
}
