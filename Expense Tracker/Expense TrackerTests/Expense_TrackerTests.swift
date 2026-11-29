//
//  Expense_TrackerTests.swift
//  Expense TrackerTests
//

import XCTest
import SwiftData
@testable import Expense_Tracker

final class Expense_TrackerTests: XCTestCase {

    func testTotalThisMonthOnlyCountsCurrentMonthExpenses() {
        let calendar = Calendar.current
        let now = Date.now
        let currentMonthExpense = makeExpense(
            title: "Coffee",
            amount: 12.5,
            date: now,
            category: .food
        )
        let olderDate = calendar.date(byAdding: .month, value: -1, to: now) ?? now
        let lastMonthExpense = makeExpense(
            title: "Rent",
            amount: 900,
            date: olderDate,
            category: .housing
        )

        let total = ExpenseStore.totalThisMonth(from: [currentMonthExpense, lastMonthExpense])

        XCTAssertEqual(total, 12.5, accuracy: 0.001)
    }

    func testFilteredExpensesHonorsSearchCategoryAndPeriod() {
        let calendar = Calendar.current
        let now = Date.now
        let thisWeek = makeExpense(
            title: "Lunch",
            amount: 18,
            date: now,
            category: .food,
            notes: "Team lunch"
        )
        let wrongCategory = makeExpense(
            title: "Taxi",
            amount: 25,
            date: now,
            category: .transport
        )
        let olderDate = calendar.date(byAdding: .month, value: -4, to: now) ?? now
        let outsidePeriod = makeExpense(
            title: "Old lunch",
            amount: 10,
            date: olderDate,
            category: .food
        )

        let filtered = ExpenseStore.filtered(
            expenses: [thisWeek, wrongCategory, outsidePeriod],
            period: .thisMonth,
            searchText: "lunch",
            category: .food
        )

        XCTAssertEqual(filtered.count, 1)
        XCTAssertEqual(filtered.first?.title, "Lunch")
    }

    func testCategoryBreakdownComputesTotalsAndPercentages() {
        let now = Date.now
        let groceries = makeExpense(title: "Groceries", amount: 30, date: now, category: .food)
        let dinner = makeExpense(title: "Dinner", amount: 20, date: now, category: .food)
        let cab = makeExpense(title: "Cab", amount: 50, date: now, category: .transport)

        let breakdown = ExpenseStore.categoryBreakdown(from: [groceries, dinner, cab], for: now)

        XCTAssertEqual(breakdown.count, 2)
        XCTAssertEqual(breakdown.first?.category, .food)
        XCTAssertEqual(try XCTUnwrap(breakdown.first?.total), 50, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(breakdown.first?.percentage), 50, accuracy: 0.001)
        XCTAssertEqual(breakdown.last?.category, .transport)
    }

    func testCSVExportAndImportRoundTripPreservesQuotedFields() throws {
        let sourceContext = try makeInMemoryContext()
        let importContext = try makeInMemoryContext()
        let viewModel = SettingsViewModel()
        let expense = Expense(
            title: "Dinner, Drinks",
            amount: 42.75,
            date: Date(timeIntervalSince1970: 1_717_171_717),
            category: .food,
            paymentMethod: .card,
            notes: "Included \"dessert\"\nand tip"
        )

        sourceContext.insert(expense)
        viewModel.exportCSV(expenses: [expense])

        guard let exportURL = viewModel.exportedFile?.url else {
            return XCTFail("Expected export file URL")
        }

        viewModel.importCSV(url: exportURL, context: importContext)

        let importedExpenses = try importContext.fetch(FetchDescriptor<Expense>())
        XCTAssertEqual(importedExpenses.count, 1)
        XCTAssertEqual(importedExpenses.first?.id, expense.id)
        XCTAssertEqual(importedExpenses.first?.title, expense.title)
        XCTAssertEqual(importedExpenses.first?.notes, expense.notes)
    }

    func testCSVImportSkipsExistingExpenseIDs() throws {
        let sourceContext = try makeInMemoryContext()
        let importContext = try makeInMemoryContext()
        let viewModel = SettingsViewModel()
        let expense = Expense(
            id: UUID(),
            title: "Groceries",
            amount: 15,
            date: Date(timeIntervalSince1970: 1_717_171_717),
            category: .food,
            paymentMethod: .cash,
            notes: "Weekly shop"
        )

        sourceContext.insert(expense)
        importContext.insert(
            Expense(
                id: expense.id,
                title: expense.title,
                amount: expense.amount,
                date: expense.date,
                category: expense.category,
                paymentMethod: expense.paymentMethod,
                notes: expense.notes
            )
        )
        try importContext.save()

        viewModel.exportCSV(expenses: [expense])

        guard let exportURL = viewModel.exportedFile?.url else {
            return XCTFail("Expected export file URL")
        }

        viewModel.importCSV(url: exportURL, context: importContext)

        let importedExpenses = try importContext.fetch(FetchDescriptor<Expense>())
        XCTAssertEqual(importedExpenses.count, 1)
        XCTAssertEqual(viewModel.importedCount, 0)
    }

    func testCSVImportAcceptsLegacyExportFormatWithoutIDColumn() throws {
        let context = try makeInMemoryContext()
        let viewModel = SettingsViewModel()
        let csv = """
        Title,Amount,Category,Payment Method,Date,Notes
        Foodie 11 and drink,3700.00,Food & Drink,Cash,2026-03-05T19:04:53Z,
        Tfare,1300.00,Transport,Cash,2026-03-05T19:00:40Z,
        """
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("legacy-import.csv")
        try csv.write(to: url, atomically: true, encoding: .utf8)

        viewModel.importCSV(url: url, context: context)

        let importedExpenses = try context.fetch(FetchDescriptor<Expense>())
        XCTAssertEqual(importedExpenses.count, 2)
        XCTAssertEqual(importedExpenses.first?.paymentMethod, .cash)
        XCTAssertEqual(viewModel.importedCount, 2)
    }

    private func makeInMemoryContext() throws -> ModelContext {
        let schema = Schema([Expense.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        return ModelContext(container)
    }

    func testEmailValidationAndNormalization() {
        XCTAssertTrue(AuthManager.isValidEmail("dami@example.com"))
        XCTAssertFalse(AuthManager.isValidEmail("dami@example"))
        XCTAssertFalse(AuthManager.isValidEmail("@example.com"))
        XCTAssertFalse(AuthManager.isValidEmail("dami example@x.com"))
        XCTAssertEqual(AuthManager.normalize("  Dami@Example.COM "), "dami@example.com")
    }

    func testNewExpenseDefaultsAreCloudKitSafe() {
        let expense = makeExpense(title: "Bus", amount: -3.5, date: .now, category: .transport)
        XCTAssertEqual(expense.amount, 3.5, accuracy: 0.001, "Amounts are always stored as positive")
        XCTAssertNil(expense.receiptImageData)
    }

    private func makeExpense(
        title: String,
        amount: Double,
        date: Date,
        category: ExpenseCategory,
        paymentMethod: PaymentMethod = .card,
        notes: String = ""
    ) -> Expense {
        Expense(
            title: title,
            amount: amount,
            date: date,
            category: category,
            paymentMethod: paymentMethod,
            notes: notes
        )
    }
}
