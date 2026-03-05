//
//  InsightsView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 18/02/2026.
//

//
//  InsightsView.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {

    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Environment(\.themeManager) var themeManager
    @State private var vm = InsightsViewModel()

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        ZStack {
            theme.backgroundPrimary.ignoresSafeArea()

            if expenses.isEmpty {
                emptyState
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {

                        headerView
                            .padding(.horizontal, 16)
                            .padding(.top, 8)

                        // 1. Monthly spending chart
                        monthlyChartCard
                            .padding(.horizontal, 16)

                        // 2. Quick stats row
                        statsRow
                            .padding(.horizontal, 16)

                        // 3. Day of week heatmap
                        dayOfWeekCard
                            .padding(.horizontal, 16)

                        // 4. Top categories
                        topCategoriesCard
                            .padding(.horizontal, 16)

                        // 5. Bottom stat cards
                        bottomStatsRow
                            .padding(.horizontal, 16)

                        Spacer().frame(height: 20)
                    }
                }
            }
        }
        .navigationBarHidden(true)
    }

    // MARK: - Header
    private var headerView: some View {
        HStack {
            Text("Insights")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(theme.textPrimary)

            Spacer()

            // Year selector
            let years = vm.availableYears(from: expenses)
            HStack(spacing: 4) {
                ForEach(years, id: \.self) { year in
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                            vm.selectedYear = year
                        }
                    }) {
                        Text(String(year))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(vm.selectedYear == year ? .white : theme.textSecondary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(
                                Capsule()
                                    .fill(vm.selectedYear == year ? theme.accent : theme.backgroundCard)
                                    .overlay(
                                        Capsule().strokeBorder(
                                            vm.selectedYear == year ? theme.accent : theme.border,
                                            lineWidth: 1
                                        )
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Monthly Chart Card
    private var monthlyChartCard: some View {
        let totals = vm.monthlyTotals(expenses)
        let maxVal = totals.map(\.total).max() ?? 1

        return InsightCard {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Monthly Spending")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.textTertiary)
                        .textCase(.uppercase)
                        .kerning(0.8)
                    Text(vm.yearTotal(expenses).toCurrency())
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.textPrimary)
                }

                // Bar chart using Charts framework
                Chart(totals) { item in
                    BarMark(
                        x: .value("Month", item.month),
                        y: .value("Amount", item.total)
                    )
                    .foregroundStyle(
                        item.date.isSameMonth(as: .now)
                        ? theme.accent
                        : theme.accent.opacity(0.3)
                    )
                    .cornerRadius(5)
                }
                .chartYAxis(.hidden)
                .chartXAxis {
                    AxisMarks(values: .automatic) { _ in
                        AxisValueLabel()
                            .font(.caption2)
                            .foregroundStyle(theme.textTertiary)
                    }
                }
                .frame(height: 140)
                .chartYScale(domain: 0...(maxVal * 1.2))
            }
        }
    }

    // MARK: - Stats Row (Avg Daily + Biggest Day)
    private var statsRow: some View {
        HStack(spacing: 12) {
            // Avg Daily
            InsightCard {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Avg. Daily", systemImage: "calendar.day.timeline.left")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.textTertiary)
                        .textCase(.uppercase)
                        .kerning(0.5)

                    Text(vm.avgDailySpend(expenses).toCurrency())
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.textPrimary)

                    let change = vm.avgDailyChange(expenses)
                    if change != 0 {
                        HStack(spacing: 3) {
                            Image(systemName: change >= 0 ? "arrow.up.right" : "arrow.down.right")
                                .font(.caption2.weight(.bold))
                            Text(abs(change).toPercent(decimals: 1))
                                .font(.caption.weight(.semibold))
                        }
                        .foregroundStyle(change >= 0 ? theme.negative : theme.positive)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            // Biggest Day
            InsightCard {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Biggest Day", systemImage: "flame.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.textTertiary)
                        .textCase(.uppercase)
                        .kerning(0.5)

                    if let biggest = vm.biggestSpendDay(expenses) {
                        Text(biggest.amount.toCurrency())
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(theme.textPrimary)
                        Text(biggest.day)
                            .font(.caption)
                            .foregroundStyle(theme.textSecondary)
                    } else {
                        Text("—")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(theme.textTertiary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    // MARK: - Day of Week Card
    private var dayOfWeekCard: some View {
        let days = vm.dayOfWeekTotals(expenses)
        let maxVal = days.map(\.total).max() ?? 1

        return InsightCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Spending by Day")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.textTertiary)
                    .textCase(.uppercase)
                    .kerning(0.8)

                HStack(alignment: .bottom, spacing: 6) {
                    ForEach(days) { day in
                        let fraction = maxVal > 0 ? day.total / maxVal : 0
                        let isHighest = day.total == maxVal && maxVal > 0

                        VStack(spacing: 6) {
                            // Bar
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(isHighest ? theme.accent : theme.accent.opacity(0.25))
                                .frame(height: max(4, fraction * 80))
                                .frame(maxWidth: .infinity)

                            Text(day.shortDay)
                                .font(.caption2.weight(isHighest ? .bold : .regular))
                                .foregroundStyle(isHighest ? theme.accent : theme.textTertiary)
                        }
                    }
                }
                .frame(height: 100, alignment: .bottom)

                // Description
                if let busiest = days.max(by: { $0.total < $1.total }), busiest.total > 0 {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(theme.accent)
                            .frame(width: 6, height: 6)
                        Text("You spend the most on \(busiest.day)s")
                            .font(.caption)
                            .foregroundStyle(theme.textSecondary)
                    }
                }
            }
        }
    }

    // MARK: - Top Categories Card
    private var topCategoriesCard: some View {
        let categories = vm.topCategories(expenses)

        return InsightCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Top Categories")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.textTertiary)
                        .textCase(.uppercase)
                        .kerning(0.8)
                    Spacer()
                    Text("This month")
                        .font(.caption)
                        .foregroundStyle(theme.textTertiary)
                }

                if categories.isEmpty {
                    Text("No spending this month")
                        .font(.subheadline)
                        .foregroundStyle(theme.textTertiary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                } else {
                    VStack(spacing: 14) {
                        ForEach(categories.prefix(5)) { item in
                            VStack(spacing: 6) {
                                HStack {
                                    // Icon + name
                                    HStack(spacing: 8) {
                                        ZStack {
                                            Circle()
                                                .fill(item.category.color.opacity(0.15))
                                                .frame(width: 30, height: 30)
                                            Image(systemName: item.category.icon)
                                                .font(.system(size: 13))
                                                .foregroundStyle(item.category.color)
                                        }
                                        Text(item.category.rawValue)
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(theme.textPrimary)
                                    }
                                    Spacer()
                                    // Amount + percentage
                                    HStack(spacing: 8) {
                                        Text(item.total.toCurrency())
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(theme.textPrimary)
                                        Text(item.percentage.toPercent(decimals: 0))
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(theme.textSecondary)
                                            .frame(width: 36, alignment: .trailing)
                                    }
                                }

                                // Progress bar
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                                            .fill(theme.backgroundSecondary)
                                            .frame(height: 5)
                                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                                            .fill(item.category.color)
                                            .frame(width: geo.size.width * (item.percentage / 100), height: 5)
                                    }
                                }
                                .frame(height: 5)
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Bottom Stats Row (Streak + Top Merchant)
    private var bottomStatsRow: some View {
        HStack(spacing: 12) {

            // Logging Streak
            InsightCard {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Log Streak", systemImage: "bolt.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.textTertiary)
                        .textCase(.uppercase)
                        .kerning(0.5)

                    let streak = vm.spendingStreak(expenses)
                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        Text("\(streak)")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(streak > 0 ? theme.accent : theme.textTertiary)
                        Text(streak == 1 ? "day" : "days")
                            .font(.subheadline)
                            .foregroundStyle(theme.textSecondary)
                    }

                    Text(streak > 0 ? "Keep it up! 🔥" : "Log today to start")
                        .font(.caption)
                        .foregroundStyle(theme.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            // Top Merchant
            InsightCard {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Top Merchant", systemImage: "storefront.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.textTertiary)
                        .textCase(.uppercase)
                        .kerning(0.5)

                    if let merchant = vm.topMerchant(expenses) {
                        Text(merchant.name)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(theme.textPrimary)
                            .lineLimit(2)

                        HStack(spacing: 3) {
                            Text("\(merchant.count)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(theme.accent)
                            Text(merchant.count == 1 ? "purchase" : "purchases")
                                .font(.caption)
                                .foregroundStyle(theme.textSecondary)
                            Text("this month")
                                .font(.caption)
                                .foregroundStyle(theme.textTertiary)
                        }
                    } else {
                        Text("—")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(theme.textTertiary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle()
                    .fill(theme.accentMuted)
                    .frame(width: 100, height: 100)
                Image(systemName: "chart.pie.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(theme.accent)
            }
            VStack(spacing: 8) {
                Text("No insights yet")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(theme.textPrimary)
                Text("Add some expenses and your\nspending insights will appear here.")
                    .font(.subheadline)
                    .foregroundStyle(theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            Spacer()
        }
    }
}

// MARK: - InsightCard wrapper
struct InsightCard<Content: View>: View {
    @ViewBuilder let content: () -> Content
    @Environment(\.themeManager) var themeManager

    var body: some View {
        let theme = themeManager.current
        content()
            .padding(16)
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

// MARK: - Preview
#Preview {
    InsightsView()
        .withTheme()
        .modelContainer(for: Expense.self, inMemory: true)
}
