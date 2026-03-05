//
//  DashboardView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 18/02/2026.
//

//
//  DashboardView.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData

struct DashboardView: View {

    // MARK: - Data
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Environment(\.themeManager) var themeManager
    @Environment(AppCoordinator.self) var coordinator

    // MARK: - Local State
    @State private var viewModel = DashboardViewModel()
    @State private var selectedYear: Int = Calendar.current.component(.year, from: .now)

    private var theme: AppTheme { themeManager.current }

    // MARK: - Filtered by year for chart
    private var expensesForYear: [Expense] {
        expenses.filter {
            Calendar.current.component(.year, from: $0.date) == selectedYear
        }
    }

    var body: some View {
        ZStack {
            // Background
            theme.backgroundPrimary.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {

                    // MARK: - Header
                    headerView

                    // MARK: - Spending Card
                    SpendingCardView(
                        total: viewModel.totalThisMonth(expenses),
                        change: viewModel.monthChange(expenses),
                        onAddExpense: {
                            coordinator.presentSheet(.addExpense)
                        },
                        onBreakdown: {
                            coordinator.presentSheet(.breakdown)
                        }
                    )

                    // MARK: - Spending Breakdown Chart
                    SpendingBreakdownCard(
                        monthlyTotals: viewModel.monthlyTotals(expensesForYear),
                        categoryBreakdown: viewModel.categoryBreakdown(expenses),
                        selectedMonth: viewModel.selectedChartMonth,
                        isShowingPie: viewModel.isShowingPieChart,
                        onBarTap: { month in
                            viewModel.selectBar(month)
                        },
                        onBack: {
                            viewModel.showBarChart()
                        },
                        selectedYear: selectedYear,
                        onYearChange: { year in
                            selectedYear = year
                        }
                    )

                    // MARK: - Recent Spendings
                    RecentSpendingsView(
                        expenses: viewModel.recentExpenses(expenses),
                        onSeeAll: {
                            coordinator.switchTab(1)  // go to Expenses tab
                        },
                        onTap: { expense in
                            coordinator.presentSheet(.expenseDetail(id: expense.id))
                        }
                    )

                    // Bottom padding for tab bar
                    Spacer().frame(height: 20)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
        .navigationBarHidden(true)
    }

    // MARK: - Header
    private var headerView: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.greeting)
                    .font(.subheadline)
                    .foregroundStyle(theme.textSecondary)
                Text("SpendWise")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textPrimary)
            }

            Spacer()

            // Notification bell
            Button(action: {
                // Navigate to notifications / show last summary
            }) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(theme.textSecondary)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle().fill(theme.backgroundCard)
                        )

                    // Unread badge — shown when there's a weekly summary available
                    if hasNotificationBadge {
                        Circle()
                            .fill(theme.accent)
                            .frame(width: 10, height: 10)
                            .offset(x: 2, y: -2)
                    }
                }
            }
        }
        .padding(.top, 8)
    }

    // Simple rule: show badge on Mondays (weekly summary day)
    private var hasNotificationBadge: Bool {
        Calendar.current.component(.weekday, from: .now) == 2
    }
}

// MARK: - Preview
#Preview {
    DashboardView()
        .withTheme()
        .environment(AppCoordinator.preview)
        .modelContainer(for: Expense.self, inMemory: true)
}
