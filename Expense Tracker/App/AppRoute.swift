//
//  AppRoute.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 18/02/2026.
//

//
//  AppRoute.swift
//  Expense Tracker
//

import Foundation

enum AppRoute: Hashable {
    case expenseDetail(id: UUID)
    case editExpense(id: UUID)
    case breakdown              // category breakdown screen
    case allExpenses            // navigate from "See All" on dashboard
}
