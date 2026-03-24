//
//  BreakdownView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  BreakdownView.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData
import Charts

struct BreakdownView: View {

    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themeManager) var themeManager

    @State private var selectedMonth: Date = {
        // Start on current month
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: .now)
        return cal.date(from: comps) ?? .now
    }()
    @State private var selectedCategory: CategoryBreakdown? = nil

    private var theme: AppTheme { themeManager.current }

    // MARK: - Expenses for selected month
    private var monthExpenses: [Expense] {
        let cal = Calendar.current
        return expenses.filter { cal.isDate($0.date, equalTo: selectedMonth, toGranularity: .month) }
    }

    private var totalSpent: Double {
        monthExpenses.reduce(0) { $0 + $1.amount }
    }

    private var categories: [CategoryBreakdown] {
        ExpenseStore.categoryBreakdown(from: expenses, for: selectedMonth)
    }

    // MARK: - Month navigation bounds
    private var canGoBack: Bool {
        guard let oldest = expenses.map(\.date).min() else { return false }
        return selectedMonth > Calendar.current.startOfMonth(for: oldest)
    }

    private var canGoForward: Bool {
        let cal = Calendar.current
        let currentMonth = cal.startOfMonth(for: .now)
        return selectedMonth < currentMonth
    }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.backgroundPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {

                        // MARK: Month Navigator
                        monthNavigator

                        // MARK: Total
                        totalCard

                        // MARK: Donut Chart
                        if !categories.isEmpty {
                            donutChart
                        }

                        // MARK: Category List
                        categoryList

                        Spacer().frame(height: 20)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Breakdown")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(theme.accent)
                        .fontWeight(.semibold)
                }
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Month Navigator
    private var monthNavigator: some View {
        HStack {
            Button(action: { shiftMonth(-1) }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(canGoBack ? theme.accent : theme.textTertiary)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(theme.backgroundCard))
            }
            .disabled(!canGoBack)

            Spacer()

            VStack(spacing: 2) {
                Text(monthTitle)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textPrimary)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.3), value: selectedMonth)
                Text("\(monthExpenses.count) transactions")
                    .font(.caption)
                    .foregroundStyle(theme.textTertiary)
            }

            Spacer()

            Button(action: { shiftMonth(1) }) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(canGoForward ? theme.accent : theme.textTertiary)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(theme.backgroundCard))
            }
            .disabled(!canGoForward)
        }
        .padding(.top, 4)
    }

    // MARK: - Total Card
    private var totalCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("TOTAL SPENT")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.textTertiary)
                    .kerning(0.8)
                Text(totalSpent.toCurrency())
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textPrimary)
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.3), value: totalSpent)
            }

            Spacer()

            // Avg per day
            VStack(alignment: .trailing, spacing: 4) {
                Text("AVG / DAY")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.textTertiary)
                    .kerning(0.8)
                let days = max(1, daysInMonth)
                Text((totalSpent / Double(days)).toCurrency())
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textSecondary)
            }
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

    // MARK: - Donut Chart
    private var donutChart: some View {
        ZStack {
            // Chart
            Chart(categories) { item in
                SectorMark(
                    angle: .value("Amount", item.total),
                    innerRadius: .ratio(0.58),
                    angularInset: 2
                )
                .foregroundStyle(item.category.color)
                .opacity(selectedCategory == nil || selectedCategory?.category == item.category ? 1 : 0.3)
                .cornerRadius(4)
            }
            .frame(height: 220)

            // Centre label
            VStack(spacing: 4) {
                if let sel = selectedCategory {
                    Image(systemName: sel.category.icon)
                        .font(.system(size: 22))
                        .foregroundStyle(sel.category.color)
                    Text(sel.total.toCurrency())
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.textPrimary)
                    Text(sel.percentage.toPercent(decimals: 0))
                        .font(.caption)
                        .foregroundStyle(theme.textSecondary)
                } else {
                    Text(categories.count == 1 ? categories[0].category.rawValue : "\(categories.count)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(theme.textPrimary)
                    Text(categories.count == 1 ? "" : "categories")
                        .font(.caption)
                        .foregroundStyle(theme.textSecondary)
                }
            }
        }
        .onTapGesture { selectedCategory = nil }
        .padding(.vertical, 8)
    }

    // MARK: - Category List
//    private var categoryList: some View {
//        VStack(spacing: 0) {
//            ForEach(Array(categories.enumerated()), id: \.element.id) { index, item in
//                Button(action: {
//                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
//                        selectedCategory = selectedCategory?.category == item.category ? nil : item
//                    }
//                }) {
//                    HStack(spacing: 14) {
//                        // Icon
//                        ZStack {
//                            Circle()
//                                .fill(item.category.color.opacity(0.15))
//                                .frame(width: 42, height: 42)
//                            Image(systemName: item.category.icon)
//                                .font(.system(size: 17))
//                                .foregroundStyle(item.category.color)
//                        }
//
//                        // Name + bar
//                        VStack(alignment: .leading, spacing: 6) {
//                            HStack {
//                                Text(item.category.rawValue)
//                                    .font(.subheadline.weight(.semibold))
//                                    .foregroundStyle(theme.textPrimary)
//                                Spacer()
//                                Text(item.total.toCurrency())
//                                    .font(.subheadline.weight(.bold))
//                                    .foregroundStyle(theme.textPrimary)
//                            }
//
//                            GeometryReader { geo in
//                                ZStack(alignment: .leading) {
//                                    RoundedRectangle(cornerRadius: 3)
//                                        .fill(theme.backgroundSecondary)
//                                        .frame(height: 5)
//                                    RoundedRectangle(cornerRadius: 3)
//                                        .fill(item.category.color)
//                                        .frame(width: geo.size.width * (item.percentage / 100), height: 5)
//                                        .animation(.spring(response: 0.5, dampingFraction: 0.75), value: item.percentage)
//                                }
//                            }
//                            .frame(height: 5)
//
//                            HStack {
//                                Text("\(item.count) transaction\(item.count == 1 ? "" : "s")")
//                                    .font(.caption)
//                                    .foregroundStyle(theme.textTertiary)
//                                Spacer()
//                                Text(item.percentage.toPercent(decimals: 1))
//                                    .font(.caption.weight(.semibold))
//                                    .foregroundStyle(item.category.color)
//                            }
//                        }
//                    }
//                    .padding(.vertical, 14)
//                    .padding(.horizontal, 16)
//                    .background(
//                        RoundedRectangle(cornerRadius: 0)
//                            .fill(selectedCategory?.category == item.category
//                                  ? item.category.color.opacity(0.07)
//                                  : Color.clear)
//                    )
//                }
//                .buttonStyle(.plain)
//
//                if index < categories.count - 1 {
//                    Divider()
//                        .background(theme.border)
//                        .padding(.leading, 72)
//                }
//            }
//        }
//        .background(
//            RoundedRectangle(cornerRadius: 20, style: .continuous)
//                .fill(theme.backgroundCard)
//                .overlay(
//                    RoundedRectangle(cornerRadius: 20, style: .continuous)
//                        .strokeBorder(theme.border, lineWidth: 1)
//                )
//        )
//        .overlay(
//            Group {
//                if categories.isEmpty {
//                    VStack(spacing: 10) {
//                        Image(systemName: "tray")
//                            .font(.system(size: 28))
//                            .foregroundStyle(theme.textTertiary)
//                        Text("No spending this month")
//                            .font(.subheadline)
//                            .foregroundStyle(theme.textTertiary)
//                    }
//                    .frame(maxWidth: .infinity)
//                    .padding(.vertical, 40)
//                }
//            }
//        )
//    }
    
    private var categoryList: some View {
        VStack(spacing: 0) {

            ForEach(categories.indices, id: \.self) { index in
                let item = categories[index]

                CategoryRowView(
                    item: item,
                    isSelected: selectedCategory?.category == item.category,
                    theme: theme
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                        selectedCategory =
                            selectedCategory?.category == item.category ? nil : item
                    }
                }

                if index < categories.count - 1 {
                    Divider()
                        .background(theme.border)
                        .padding(.leading, 72)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(theme.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(theme.border, lineWidth: 1)
                )
        )
        .overlay {
            if categories.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "tray")
                        .font(.system(size: 28))
                        .foregroundStyle(theme.textTertiary)

                    Text("No spending this month")
                        .font(.subheadline)
                        .foregroundStyle(theme.textTertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            }
        }
    }

    // MARK: - Helpers
    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: selectedMonth)
    }

    private var daysInMonth: Int {
        Calendar.current.range(of: .day, in: .month, for: selectedMonth)?.count ?? 30
    }

    private func shiftMonth(_ delta: Int) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            selectedMonth = Calendar.current.date(
                byAdding: .month, value: delta, to: selectedMonth
            ) ?? selectedMonth
            selectedCategory = nil
        }
    }
}

// MARK: - Calendar extension
extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        let comps = dateComponents([.year, .month], from: date)
        return self.date(from: comps) ?? date
    }
}

// MARK: - Preview
//#Preview {
//    BreakdownView()
//        .withTheme()
//        .modelContainer(for: Expense.self, inMemory: true)
//}
