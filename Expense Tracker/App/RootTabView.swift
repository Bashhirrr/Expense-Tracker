//
//  RootTabView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 18/02/2026.
//
//
//  RootTabView.swift
//  Expense Tracker
//

//
//  RootTabView.swift
//  Expense Tracker
//

//import SwiftUI
//import SwiftData
//
//struct RootTabView: View {
//
//    @Environment(\.themeManager) var themeManager
//    @State var coordinator = AppCoordinator()
//
//    private var theme: AppTheme { themeManager.current }
//
//    var body: some View {
//        NavigationStack(path: $coordinator.path) {
//
//            TabView(selection: $coordinator.selectedTab) {
//
//                DashboardView()
//                    .tabItem { Label("Home", systemImage: "house.fill") }
//                    .tag(0)
//
//                ExpensesView()
//                    .tabItem { Label("Expenses", systemImage: "list.bullet.rectangle") }
//                    .tag(1)
//
//                InsightsView()
//                    .tabItem { Label("Insights", systemImage: "chart.pie.fill") }
//                    .tag(2)
//
//                SettingsView()
//                    .tabItem { Label("Settings", systemImage: "gear") }
//                    .tag(3)
//            }
//            .tint(theme.accent)
//            .navigationDestination(for: AppRoute.self) { route in
//                switch route {
//                case .expenseDetail(let id):
//                    ExpenseDetailView(expenseID: id)
//                case .editExpense(let id):
//                    EditExpenseSheetWrapper(expenseID: id)
//                case .breakdown:
//                    Text("Breakdown Screen") // Step 6
//                case .allExpenses:
//                    ExpensesView()
//                }
//            }
//        }
//        .sheet(item: $coordinator.activeSheet) { sheet in
//            switch sheet {
//            case .addExpense:
//                AddExpenseView()
//            case .editExpense(let id):
//                EditExpenseSheetWrapper(expenseID: id)
//            case .expenseDetail(let id):
//                ExpenseDetailView(expenseID: id)
//            case .breakdown:
//                Text("Breakdown Sheet")    // Step 6
//            case .currencyPicker:
//                Text("Currency Picker")   // Step 7
//            case .filterSheet:
//                Text("Filter Sheet")      // Step 5
//            }
//        }
//        .fullScreenCover(item: $coordinator.activeFullScreenCover) { route in
//            switch route {
//            case .clearAllData:
//                Text("Clear All Data")    // Step 7
//            case .onboarding:
//                Text("Onboarding")
//            }
//        }
//        .environment(coordinator)
//        .preferredColorScheme(.dark)
//    }
//}
//
//// MARK: - Edit wrapper (fetches expense then opens AddExpenseView in edit mode)
//struct EditExpenseSheetWrapper: View {
//    let expenseID: UUID
//    @Query private var expenses: [Expense]
//    
//    init(expenseID: UUID) {
//            self.expenseID = expenseID
//        }
//
//
//    private var expense: Expense? {
//        expenses.first { $0.id == expenseID }
//    }
//
//    var body: some View {
//        if let expense {
//            AddExpenseView(expenseToEdit: expense)
//        }
//    }
//}



//
//  RootTabView.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData

struct RootTabView: View {

    @Environment(\.themeManager) var themeManager
    @State var coordinator = AppCoordinator()

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        NavigationStack(path: $coordinator.path) {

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
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .expenseDetail(let id):
                    ExpenseDetailView(expenseID: id)
                case .editExpense(let id):
                    EditExpenseSheetWrapper(expenseID: id)
                case .breakdown:
                    Text("Breakdown Screen") // Step 6
                case .allExpenses:
                    ExpensesView()
                }
            }
        }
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
            case .currencyPicker:
                CurrencyPickerSheet()
            case .filterSheet:
                EmptyView() // handled directly in ExpensesView via showFilterSheet state
            }
        }
        .fullScreenCover(item: $coordinator.activeFullScreenCover) { route in
            switch route {
            case .clearAllData:
                Text("Clear All Data")    // Step 7
            case .onboarding:
                Text("Onboarding")
            }
        }
        .environment(coordinator)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Edit wrapper (fetches expense then opens AddExpenseView in edit mode)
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
