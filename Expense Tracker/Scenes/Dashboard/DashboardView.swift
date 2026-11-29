//
//  DashboardView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 18/02/2026.

import SwiftUI
import SwiftData

struct DashboardView: View {

    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Environment(\.themeManager) var themeManager
    @Environment(\.notificationManager) var notifManager
    @Environment(\.authManager) var authManager
    @Environment(AppCoordinator.self) var coordinator

    @State private var viewModel = DashboardViewModel()
    @State private var selectedYear: Int = Calendar.current.component(.year, from: .now)
    @State private var showNotifications = false

    private var theme: AppTheme { themeManager.current }

    private var expensesForYear: [Expense] {
        expenses.filter {
            Calendar.current.component(.year, from: $0.date) == selectedYear
        }
    }

    var body: some View {
        ZStack {
            theme.backgroundPrimary.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {

                    headerView

                    SpendingCardView(
                        total: viewModel.totalThisMonth(expenses),
                        change: viewModel.monthChange(expenses),
                        onAddExpense: { coordinator.presentSheet(.addExpense) },
                        onBreakdown:  { coordinator.presentSheet(.breakdown) }
                    )

                    SpendingBreakdownCard(
                        monthlyTotals:      viewModel.monthlyTotals(expensesForYear),
                        categoryBreakdown:  viewModel.categoryBreakdown(expenses),
                        selectedMonth:      viewModel.selectedChartMonth,
                        isShowingPie:       viewModel.isShowingPieChart,
                        onBarTap:           { viewModel.selectBar($0) },
                        onBack:             { viewModel.showBarChart() },
                        selectedYear:       selectedYear,
                        onYearChange:       { selectedYear = $0 }
                    )

                    RecentSpendingsView(
                        expenses: viewModel.recentExpenses(expenses),
                        onSeeAll: { coordinator.switchTab(1) },
                        onTap:    { coordinator.presentSheet(.expenseDetail(id: $0.id)) }
                    )

                    Spacer().frame(height: 20)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showNotifications) {
            NotificationsSheet()
        }
        .onAppear {
            notifManager.refresh(expenses: expenses)
        }
        .onChange(of: expenses.count) {
            notifManager.refresh(expenses: expenses)
        }
    }

    private var displayName: String {
        guard let user = authManager.currentUser, !user.isGuest,
              let first = user.name.split(separator: " ").first else { return "SpendWise" }
        return String(first)
    }

    // MARK: - Header
    private var headerView: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.greeting)
                    .font(.subheadline)
                    .foregroundStyle(theme.textSecondary)
                Text(displayName)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.textPrimary)
            }

            Spacer()

            // Bell — badge only when there are real unread notifications
            Button(action: { showNotifications = true }) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: notifManager.hasUnread ? "bell.fill" : "bell")
                        .font(.system(size: 20))
                        .foregroundStyle(notifManager.hasUnread ? theme.accent : theme.textSecondary)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(theme.backgroundCard))

                    if notifManager.hasUnread {
                        ZStack {
                            Circle().fill(theme.backgroundPrimary).frame(width: 14, height: 14)
                            Circle().fill(theme.negative).frame(width: 10, height: 10)
                        }
                        .offset(x: 3, y: -3)
                    }
                }
            }
        }
        .padding(.top, 8)
    }
}

#Preview {
    DashboardView()
        .withTheme()
        .environment(AppCoordinator.preview)
        .environment(\.notificationManager, AppNotificationManager.shared)
        .modelContainer(for: Expense.self, inMemory: true)
}
