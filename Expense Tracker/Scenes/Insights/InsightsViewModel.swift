//
//  InsightsViewModel.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  InsightsViewModel.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData

@Observable
final class InsightsViewModel {

    // MARK: - State
    var selectedYear: Int = Calendar.current.component(.year, from: .now)

    // MARK: - Available years
    func availableYears(from expenses: [Expense]) -> [Int] {
        let years = expenses.map { Calendar.current.component(.year, from: $0.date) }
        let unique = Array(Set(years)).sorted()
        let current = Calendar.current.component(.year, from: .now)
        return unique.contains(current) ? unique : unique + [current]
    }

    // MARK: - Expenses filtered to selected year
    func yearExpenses(_ expenses: [Expense]) -> [Expense] {
        expenses.filter {
            Calendar.current.component(.year, from: $0.date) == selectedYear
        }
    }

    // MARK: - Total for selected year
    func yearTotal(_ expenses: [Expense]) -> Double {
        yearExpenses(expenses).reduce(0) { $0 + $1.amount }
    }

    // MARK: - Monthly totals (all 12 months)
    func monthlyTotals(_ expenses: [Expense]) -> [MonthlyTotal] {
        let cal = Calendar.current
        let yearExp = yearExpenses(expenses)
        return (1...12).map { month -> MonthlyTotal in
            var comps = DateComponents()
            comps.year  = selectedYear
            comps.month = month
            comps.day   = 1
            let date = cal.date(from: comps) ?? .now
            let total = yearExp.filter {
                cal.component(.month, from: $0.date) == month
            }.reduce(0) { $0 + $1.amount }
            return MonthlyTotal(month: date.shortMonthName, date: date, total: total)
        }
    }

    // MARK: - Current month expenses
    func thisMonthExpenses(_ expenses: [Expense]) -> [Expense] {
        expenses.filter { $0.date.isSameMonth(as: .now) }
    }

    // MARK: - Average daily spend (this month)
    func avgDailySpend(_ expenses: [Expense]) -> Double {
        let monthExp = thisMonthExpenses(expenses)
        guard !monthExp.isEmpty else { return 0 }
        let day = Calendar.current.component(.day, from: .now)
        return monthExp.reduce(0) { $0 + $1.amount } / Double(max(day, 1))
    }

    // MARK: - Avg daily change vs last month
    func avgDailyChange(_ expenses: [Expense]) -> Double {
        let cal = Calendar.current
        guard let lastMonth = cal.date(byAdding: .month, value: -1, to: .now) else { return 0 }
        let lastExp = expenses.filter { $0.date.isSameMonth(as: lastMonth) }
        let lastDays = cal.range(of: .day, in: .month, for: lastMonth)?.count ?? 30
        let lastAvg = lastExp.reduce(0) { $0 + $1.amount } / Double(lastDays)
        let thisAvg = avgDailySpend(expenses)
        guard lastAvg > 0 else { return 0 }
        return ((thisAvg - lastAvg) / lastAvg) * 100
    }

    // MARK: - Category breakdown (this month)
    func topCategories(_ expenses: [Expense]) -> [CategoryBreakdown] {
        ExpenseStore.categoryBreakdown(from: expenses, for: .now)
    }

    // MARK: - Day of week breakdown
    struct DayOfWeekTotal: Identifiable {
        let id = UUID()
        let day: String      // "Mon"
        let shortDay: String // "M"
        let total: Double
        let index: Int
    }

    func dayOfWeekTotals(_ expenses: [Expense]) -> [DayOfWeekTotal] {
        let days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        let short = ["S",   "M",   "T",   "W",   "T",   "F",   "S"]
        let cal = Calendar.current
        let yearExp = yearExpenses(expenses)

        return days.enumerated().map { i, day in
            let total = yearExp
                .filter { cal.component(.weekday, from: $0.date) == i + 1 }
                .reduce(0) { $0 + $1.amount }
            return DayOfWeekTotal(day: day, shortDay: short[i], total: total, index: i)
        }
    }

    // MARK: - Spending streak (consecutive days with at least one expense logged)
    func spendingStreak(_ expenses: [Expense]) -> Int {
        let cal = Calendar.current
        var date = cal.startOfDay(for: .now)
        var streak = 0

        // Walk backwards day by day
        for _ in 0..<365 {
            let hasEntry = expenses.contains {
                cal.isDate($0.date, inSameDayAs: date)
            }
            if hasEntry {
                streak += 1
                date = cal.date(byAdding: .day, value: -1, to: date) ?? date
            } else {
                break
            }
        }
        return streak
    }

    // MARK: - Top merchant (most frequent title)
    func topMerchant(_ expenses: [Expense]) -> (name: String, count: Int)? {
        let monthExp = thisMonthExpenses(expenses)
        guard !monthExp.isEmpty else { return nil }
        let counts = Dictionary(grouping: monthExp, by: { $0.title.lowercased() })
            .mapValues(\.count)
        guard let top = counts.max(by: { $0.value < $1.value }) else { return nil }
        // Get properly cased name
        let name = monthExp.first { $0.title.lowercased() == top.key }?.title ?? top.key
        return (name: name, count: top.value)
    }

    // MARK: - Biggest spend day this month
    func biggestSpendDay(_ expenses: [Expense]) -> (day: String, amount: Double)? {
        let cal = Calendar.current
        let monthExp = thisMonthExpenses(expenses)
        guard !monthExp.isEmpty else { return nil }

        let byDay = Dictionary(grouping: monthExp) {
            cal.startOfDay(for: $0.date)
        }
        guard let biggest = byDay.max(by: { a, b in
            a.value.reduce(0) { $0 + $1.amount } < b.value.reduce(0) { $0 + $1.amount }
        }) else { return nil }

        let total = biggest.value.reduce(0) { $0 + $1.amount }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return (day: formatter.string(from: biggest.key), amount: total)
    }
}
