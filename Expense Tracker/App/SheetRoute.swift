//
//  SheetRoute.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 18/02/2026.
//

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
    case currencyPicker
    case filterSheet

    var id: String {
        switch self {
        case .addExpense:          return "addExpense"
        case .editExpense(let id): return "editExpense-\(id)"
        case .expenseDetail(let id): return "detail-\(id)"
        case .breakdown:           return "breakdown"
        case .currencyPicker:      return "currencyPicker"
        case .filterSheet:         return "filterSheet"
        }
    }
}
