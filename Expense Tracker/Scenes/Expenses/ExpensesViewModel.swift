


//
//  ExpensesViewModel.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData

@Observable
final class ExpensesViewModel {

    // MARK: - Filter State
    var searchText: String = ""
    var selectedPeriod: TimePeriod = .all
    var selectedCategory: ExpenseCategory? = nil
    var isSearchFocused: Bool = false

    // MARK: - Computed: filtered + grouped
    func groupedExpenses(from expenses: [Expense]) -> [(key: String, expenses: [Expense])] {
        let filtered = ExpenseStore.filtered(
            expenses: expenses,
            period: selectedPeriod,
            searchText: searchText,
            category: selectedCategory
        )
        return ExpenseStore.grouped(expenses: filtered)
    }

    func totalFor(expenses: [Expense]) -> Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    // MARK: - Section total label
    func sectionTotal(_ expenses: [Expense]) -> String {
        let t = expenses.reduce(0) { $0 + $1.amount }
        return "-\(t.toCurrency())"
    }

    // MARK: - Quick filter pills
    let quickFilters: [TimePeriod] = [.all, .today, .thisWeek, .thisMonth, .last3Months]

    // MARK: - Clear all filters
    func clearFilters() {
        searchText = ""
        selectedPeriod = .all
        selectedCategory = nil
    }

    var hasActiveFilters: Bool {
        selectedPeriod != .all || selectedCategory != nil || !searchText.isEmpty
    }
}
