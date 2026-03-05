//
//  DashboardViewModel.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 18/02/2026.
//

//
//  DashboardViewModel.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData

@Observable
final class DashboardViewModel {

    // MARK: - State
    var selectedChartMonth: Date = .now
    var isShowingPieChart: Bool  = false   // false = bar chart, true = pie (after tap)

    // MARK: - Computed from expenses (passed in from view)
    func totalThisMonth(_ expenses: [Expense]) -> Double {
        ExpenseStore.totalThisMonth(from: expenses)
    }

    func totalLastMonth(_ expenses: [Expense]) -> Double {
        ExpenseStore.totalLastMonth(from: expenses)
    }

    func monthChange(_ expenses: [Expense]) -> Double {
        ExpenseStore.monthOverMonthChange(from: expenses)
    }

    func monthlyTotals(_ expenses: [Expense]) -> [MonthlyTotal] {
        ExpenseStore.monthlyTotals(from: expenses, months: 8)
    }

    func recentExpenses(_ expenses: [Expense]) -> [Expense] {
        Array(expenses.sorted { $0.date > $1.date }.prefix(5))
    }

    func categoryBreakdown(_ expenses: [Expense]) -> [CategoryBreakdown] {
        ExpenseStore.categoryBreakdown(from: expenses, for: selectedChartMonth)
    }

    // MARK: - Greeting
    var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 0..<12:  return "Good morning,"
        case 12..<17: return "Good afternoon,"
        case 17..<21: return "Good evening,"
        default:      return "Good night,"
        }
    }

    // MARK: - Chart interaction
    func selectBar(_ month: MonthlyTotal) {
        selectedChartMonth = month.date
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            isShowingPieChart = true
        }
    }

    func showBarChart() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            isShowingPieChart = false
        }
    }
}
