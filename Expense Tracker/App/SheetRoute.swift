//
//  SheetRoute.swift
//  Expense Tracker
//

import Foundation

enum SheetRoute: Identifiable {
    case addExpense
    case editExpense(id: UUID)
    case expenseDetail(id: UUID)
    case breakdown

    var id: String {
        switch self {
        case .addExpense:
            return "addExpense"
        case .editExpense(let id):
            return "editExpense-\(id)"
        case .expenseDetail(let id):
            return "detail-\(id)"
        case .breakdown:
            return "breakdown"
        }
    }
}
