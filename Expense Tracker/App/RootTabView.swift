//
//  RootTabView.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData

struct RootTabView: View {

    @Environment(\.themeManager) var themeManager
    @State private var coordinator = AppCoordinator()

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {
            DashboardView()
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)

            ExpensesView()
                .tabItem { Label("Expenses", systemImage: "list.bullet.rectangle") }
                .tag(1)

            InsightsView()
                .tabItem { Label("Insights", systemImage: "chart.pie.fill") }
                .tag(2)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gear") }
                .tag(3)
        }
        .tint(theme.accent)
        .sheet(item: $coordinator.activeSheet) { sheet in
            switch sheet {
            case .addExpense:
                AddExpenseView()
            case .editExpense(let id):
                EditExpenseSheetWrapper(expenseID: id)
            case .expenseDetail(let id):
                ExpenseDetailView(expenseID: id)
            case .breakdown:
                BreakdownView()
                    .withTheme()
            }
        }
        .environment(coordinator)
        .preferredColorScheme(.dark)
    }
}

struct EditExpenseSheetWrapper: View {
    let expenseID: UUID

    @Query private var expenses: [Expense]

    private var expense: Expense? {
        expenses.first { $0.id == expenseID }
    }

    var body: some View {
        if let expense {
            AddExpenseView(expenseToEdit: expense)
        }
    }
}
