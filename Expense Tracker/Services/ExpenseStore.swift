//
//  ExpenseStore.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//


//
//  ExpenseStore.swift
//  Expense Tracker
//

import Foundation
import SwiftData

// MARK: - ExpenseStore
// This is a helper layer on top of SwiftData's ModelContext.
// It's used by ViewModels to keep query logic out of views.

@Observable
final class ExpenseStore {

    // MARK: - Singleton (injected via environment in real use)
    // ViewModels will receive modelContext via @Environment(\.modelContext)
    // This class is a pure logic/analytics layer — not holding its own context.

    // MARK: - Analytics helpers (operate on an array of expenses)

    /// Total spent in the current month
    static func totalThisMonth(from expenses: [Expense]) -> Double {
        let now = Date.now
        return expenses
            .filter { $0.date.isSameMonth(as: now) }
            .reduce(0) { $0 + $1.amount }
    }

    /// Total spent in the previous month
    static func totalLastMonth(from expenses: [Expense]) -> Double {
        guard let lastMonth = Calendar.current.date(byAdding: .month, value: -1, to: .now) else { return 0 }
        return expenses
            .filter { $0.date.isSameMonth(as: lastMonth) }
            .reduce(0) { $0 + $1.amount }
    }

    /// Percentage change from last month to this month
    static func monthOverMonthChange(from expenses: [Expense]) -> Double {
        let current = totalThisMonth(from: expenses)
        let previous = totalLastMonth(from: expenses)
        guard previous > 0 else { return current > 0 ? 100 : 0 }
        return ((current - previous) / previous) * 100
    }

    /// Grouped expenses by section title (Today / Yesterday / date)
    static func grouped(expenses: [Expense], period: TimePeriod = .all) -> [(key: String, expenses: [Expense])] {
        var filtered = expenses.sorted { $0.date > $1.date }

        if let range = period.dateRange {
            filtered = filtered.filter { $0.date >= range.start && $0.date <= range.end }
        }

        let dict = Dictionary(grouping: filtered) { $0.date.sectionTitle }
        // Maintain chronological section order
        let orderedKeys = filtered.map { $0.date.sectionTitle }.uniqued()
        return orderedKeys.map { key in (key: key, expenses: dict[key] ?? []) }
    }

    /// Monthly totals for the past N months (for bar chart)
    static func monthlyTotals(from expenses: [Expense], months: Int = 8) -> [MonthlyTotal] {
        let cal = Calendar.current
        let now = Date.now
        return (0..<months).reversed().compactMap { offset -> MonthlyTotal? in
            guard let date = cal.date(byAdding: .month, value: -offset, to: now) else { return nil }
            let total = expenses
                .filter { $0.date.isSameMonth(as: date) }
                .reduce(0) { $0 + $1.amount }
            return MonthlyTotal(
                month: date.shortMonthName,
                date: date,
                total: total
            )
        }
    }

    /// Category breakdown for a given month
    static func categoryBreakdown(from expenses: [Expense], for date: Date) -> [CategoryBreakdown] {
        let monthExpenses = expenses.filter { $0.date.isSameMonth(as: date) }
        let total = monthExpenses.reduce(0) { $0 + $1.amount }
        guard total > 0 else { return [] }

        return Dictionary(grouping: monthExpenses, by: \.category)
            .map { category, items in
                let sum = items.reduce(0) { $0 + $1.amount }
                return CategoryBreakdown(
                    category: category,
                    total: sum,
                    percentage: (sum / total) * 100
                )
            }
            .sorted { $0.total > $1.total }
    }

    /// Filter + search
    static func filtered(
        expenses: [Expense],
        period: TimePeriod,
        searchText: String,
        category: ExpenseCategory?
    ) -> [Expense] {
        var result = expenses

        if let range = period.dateRange {
            result = result.filter { $0.date >= range.start && $0.date <= range.end }
        }

        if let cat = category {
            result = result.filter { $0.category == cat }
        }

        if !searchText.isEmpty {
            let q = searchText.lowercased()
            result = result.filter {
                $0.title.lowercased().contains(q) ||
                $0.category.rawValue.lowercased().contains(q) ||
                $0.notes.lowercased().contains(q)
            }
        }

        return result.sorted { $0.date > $1.date }
    }
}

// MARK: - Supporting Models (lightweight, non-SwiftData)

struct MonthlyTotal: Identifiable {
    let id = UUID()
    let month: String   // "Jan"
    let date: Date
    let total: Double
}

struct CategoryBreakdown: Identifiable {
    let id = UUID()
    let category: ExpenseCategory
    let total: Double
    let percentage: Double
}

// MARK: - Array uniqued helper
private extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
