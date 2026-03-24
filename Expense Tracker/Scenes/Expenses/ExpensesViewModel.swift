


//
//  ExpensesViewModel.swift
//  Expense Tracker
//

//import SwiftUI
//import SwiftData
//
//@Observable
//final class ExpensesViewModel {
//
//    // MARK: - Filter State
//    var searchText: String = ""
//    var selectedPeriod: TimePeriod = .all
//    var selectedCategory: ExpenseCategory? = nil
//    var isSearchFocused: Bool = false
//
//    // MARK: - Computed: filtered + grouped
//    func groupedExpenses(from expenses: [Expense]) -> [(key: String, expenses: [Expense])] {
//        let filtered = ExpenseStore.filtered(
//            expenses: expenses,
//            period: selectedPeriod,
//            searchText: searchText,
//            category: selectedCategory
//        )
//        return ExpenseStore.grouped(expenses: filtered)
//    }
//
//    func totalFor(expenses: [Expense]) -> Double {
//        expenses.reduce(0) { $0 + $1.amount }
//    }
//
//    // MARK: - Section total label
//    func sectionTotal(_ expenses: [Expense]) -> String {
//        let t = expenses.reduce(0) { $0 + $1.amount }
//        return "-\(t.toCurrency())"
//    }
//
//    // MARK: - Quick filter pills
//    let quickFilters: [TimePeriod] = [.all, .today, .thisWeek, .thisMonth, .last3Months]
//
//    // MARK: - Clear all filters
//    func clearFilters() {
//        searchText = ""
//        selectedPeriod = .all
//        selectedCategory = nil
//    }
//
//    var hasActiveFilters: Bool {
//        selectedPeriod != .all || selectedCategory != nil || !searchText.isEmpty
//    }
//}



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

    // Custom date range (set from FilterSheetView)
    var customStartDate: Date? = nil
    var customEndDate: Date? = nil

    var hasCustomRange: Bool { customStartDate != nil && customEndDate != nil }

    // MARK: - Grouped expenses
    func groupedExpenses(from expenses: [Expense]) -> [(key: String, expenses: [Expense])] {
        let filtered = filteredExpenses(from: expenses)
        return ExpenseStore.grouped(expenses: filtered)
    }

    func filteredExpenses(from expenses: [Expense]) -> [Expense] {
        var result = expenses

        // Custom date range takes priority over period pill
        if let start = customStartDate, let end = customEndDate {
            result = result.filter { $0.date >= start && $0.date <= end }
        } else {
            result = ExpenseStore.filtered(
                expenses: result,
                period: selectedPeriod,
                searchText: "",
                category: nil
            )
        }

        // Search text
        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.category.rawValue.localizedCaseInsensitiveContains(searchText) ||
                $0.notes.localizedCaseInsensitiveContains(searchText)
            }
        }

        // Category
        if let cat = selectedCategory {
            result = result.filter { $0.category == cat }
        }

        return result
    }

    func totalFor(expenses: [Expense]) -> Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    func sectionTotal(_ expenses: [Expense]) -> String {
        let t = expenses.reduce(0) { $0 + $1.amount }
        return "-\(t.toCurrency())"
    }

    // MARK: - Quick filter pills (no custom range in the row)
    let quickFilters: [TimePeriod] = [.all, .today, .thisWeek, .thisMonth, .last3Months]

    // MARK: - Apply custom range from FilterSheet
    func applyCustomRange(start: Date, end: Date) {
        customStartDate = start
        customEndDate   = end
        selectedPeriod  = .all  // clear period pill when range is active
    }

    // MARK: - Clear all filters
    func clearFilters() {
        searchText       = ""
        selectedPeriod   = .all
        selectedCategory = nil
        customStartDate  = nil
        customEndDate    = nil
    }

    var hasActiveFilters: Bool {
        selectedPeriod != .all ||
        selectedCategory != nil ||
        !searchText.isEmpty ||
        hasCustomRange
    }

    // MARK: - Active range label for pill display
    var customRangeLabel: String? {
        guard let start = customStartDate, let end = customEndDate else { return nil }
        let fmt = DateFormatter()
        fmt.dateFormat = "MMM d"
        return "\(fmt.string(from: start)) – \(fmt.string(from: end))"
    }
}
