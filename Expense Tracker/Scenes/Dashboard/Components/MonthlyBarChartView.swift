//
//  MonthlyBarChartView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  MonthlyBarChartView.swift
//  Expense Tracker
//

import SwiftUI
import Charts

// MARK: - Container (handles flip animation)
struct SpendingBreakdownCard: View {

    let monthlyTotals: [MonthlyTotal]
    let categoryBreakdown: [CategoryBreakdown]
    let selectedMonth: Date
    let isShowingPie: Bool
    let onBarTap: (MonthlyTotal) -> Void
    let onBack: () -> Void
    let selectedYear: Int
    let onYearChange: (Int) -> Void

    @Environment(\.themeManager) var themeManager
    private var theme: AppTheme { themeManager.current }

    // Available years derived from data
    private var availableYears: [Int] {
        let cal = Calendar.current
        let years = monthlyTotals.map { cal.component(.year, from: $0.date) }
        return Array(Set(years)).sorted()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            // MARK: Header
            HStack {
                Text("Spending Breakdown")
                    .font(.headline)
                    .foregroundStyle(theme.textPrimary)

                Spacer()

                if isShowingPie {
                    // Back button
                    Button(action: onBack) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.caption.weight(.semibold))
                            Text("Back")
                                .font(.subheadline.weight(.medium))
                        }
                        .foregroundStyle(theme.accent)
                    }
                } else {
                    // Year picker
                    Menu {
                        ForEach(availableYears, id: \.self) { year in
                            Button(String(year)) { onYearChange(year) }
                        }
                        // Always include current year
                        let currentYear = Calendar.current.component(.year, from: .now)
                        if !availableYears.contains(currentYear) {
                            Button(String(currentYear)) { onYearChange(currentYear) }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(String(selectedYear))
                                .font(.subheadline.weight(.medium))
                            Image(systemName: "chevron.down")
                                .font(.caption.weight(.semibold))
                        }
                        .foregroundStyle(theme.accent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule().fill(theme.accentMuted)
                        )
                    }
                }
            }

            // MARK: Chart content with flip
            ZStack {
                // Bar chart (front)
                MonthlyBarChart(
                    totals: monthlyTotals,
                    selectedMonth: selectedMonth,
                    onBarTap: onBarTap
                )
                .opacity(isShowingPie ? 0 : 1)
                .rotation3DEffect(
                    .degrees(isShowingPie ? -90 : 0),
                    axis: (x: 0, y: 1, z: 0)
                )

                // Pie chart (back)
                MonthPieChart(
                    breakdown: categoryBreakdown,
                    monthName: selectedMonth.shortMonthName
                )
                .opacity(isShowingPie ? 1 : 0)
                .rotation3DEffect(
                    .degrees(isShowingPie ? 0 : 90),
                    axis: (x: 0, y: 1, z: 0)
                )
            }
            .animation(.spring(response: 0.55, dampingFraction: 0.8), value: isShowingPie)
            .frame(height: 220)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(theme.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(theme.border, lineWidth: 1)
                )
        )
    }
}

// MARK: - Bar Chart
private struct MonthlyBarChart: View {

    let totals: [MonthlyTotal]
    let selectedMonth: Date
    let onBarTap: (MonthlyTotal) -> Void

    @Environment(\.themeManager) var themeManager
    private var theme: AppTheme { themeManager.current }

    private var maxTotal: Double {
        totals.map(\.total).max() ?? 1
    }

    var body: some View {
        if totals.isEmpty || totals.allSatisfy({ $0.total == 0 }) {
            emptyState
        } else {
            GeometryReader { geo in
                let barWidth = (geo.size.width - CGFloat(totals.count - 1) * 8) / CGFloat(totals.count)

                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(totals) { item in
                        let isSelected = item.date.isSameMonth(as: selectedMonth)
                        let heightFraction = maxTotal > 0 ? item.total / maxTotal : 0
                        let barHeight = max(4, heightFraction * (geo.size.height - 40))

                        VStack(spacing: 6) {
                            // Amount label on top of selected bar
                            if isSelected && item.total > 0 {
                                Text(item.total.toCurrency())
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundStyle(theme.textPrimary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                                    .transition(.scale.combined(with: .opacity))
                            } else {
                                Color.clear.frame(height: 16)
                            }

                            // Bar
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(
                                    isSelected
                                    ? LinearGradient(
                                        colors: [theme.accentLight, theme.accent],
                                        startPoint: .top,
                                        endPoint: .bottom
                                      )
                                    : LinearGradient(
                                        colors: [theme.backgroundSecondary, theme.backgroundSecondary],
                                        startPoint: .top,
                                        endPoint: .bottom
                                      )
                                )
                                .frame(width: barWidth, height: barHeight)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .strokeBorder(isSelected ? theme.accent.opacity(0.5) : Color.clear, lineWidth: 1)
                                )
                                .onTapGesture { onBarTap(item) }
                                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isSelected)

                            // Month label
                            Text(item.month)
                                .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                                .foregroundStyle(isSelected ? theme.accent : theme.textTertiary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 32))
                .foregroundStyle(themeManager.current.textTertiary)
            Text("No spending data yet")
                .font(.subheadline)
                .foregroundStyle(themeManager.current.textTertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Pie Chart
private struct MonthPieChart: View {

    let breakdown: [CategoryBreakdown]
    let monthName: String

    @Environment(\.themeManager) var themeManager
    private var theme: AppTheme { themeManager.current }

    var body: some View {
        if breakdown.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "chart.pie")
                    .font(.system(size: 32))
                    .foregroundStyle(theme.textTertiary)
                Text("No data for \(monthName)")
                    .font(.subheadline)
                    .foregroundStyle(theme.textTertiary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            HStack(spacing: 20) {
                // Pie
                Chart(breakdown) { item in
                    SectorMark(
                        angle: .value("Amount", item.total),
                        innerRadius: .ratio(0.55),
                        angularInset: 2
                    )
                    .foregroundStyle(item.category.color)
                    .cornerRadius(4)
                }
                .frame(width: 140, height: 140)
                .overlay {
                    VStack(spacing: 2) {
                        Text(monthName)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(theme.textSecondary)
                        Text(breakdown.reduce(0) { $0 + $1.total }.toCurrency())
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(theme.textPrimary)
                            .minimumScaleFactor(0.7)
                    }
                }

                // Legend
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(breakdown.prefix(4)) { item in
                        HStack(spacing: 8) {
                            Circle()
                                .fill(item.category.color)
                                .frame(width: 8, height: 8)
                            Text(item.category.rawValue)
                                .font(.caption)
                                .foregroundStyle(theme.textSecondary)
                                .lineLimit(1)
                            Spacer()
                            Text(item.percentage.toPercent(decimals: 0))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.textPrimary)
                        }
                    }
                    if breakdown.count > 4 {
                        Text("+ \(breakdown.count - 4) more")
                            .font(.caption)
                            .foregroundStyle(theme.textTertiary)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 4)
        }
    }
}
