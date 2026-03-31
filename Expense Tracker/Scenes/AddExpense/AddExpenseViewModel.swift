//
//  AddExpenseViewModel.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//
//
//import SwiftUI
//import SwiftData
//import PhotosUI
//
//@Observable
//final class AddExpenseViewModel {
//
//    // MARK: - Form Fields
//    var amountText: String = ""          // raw string from TextField, e.g. "12.50"
//    var title: String = ""
//    var date: Date = .now
//    var category: ExpenseCategory = .food
//    var paymentMethod: PaymentMethod = .card
//    var notes: String = ""
//    var receiptImageData: Data? = nil
//
//    // MARK: - UI State
//    var showDatePicker: Bool = false
//    var showAllCategories: Bool = false
//    var selectedPhotoItem: PhotosPickerItem? = nil
//    var isSaving: Bool = false
//    var showValidationError: Bool = false
//    var validationMessage: String = ""
//
//    // MARK: - Edit mode
//    var editingExpense: Expense? = nil
//
//    // MARK: - Computed
//
//    /// Parse the raw text to a Double. Returns 0 if empty or unparseable.
//    var amount: Double {
//        Double(amountText) ?? 0
//    }
//
//    /// True when both amount and title are filled in
//    var isValidAmount: Bool {
//        amount > 0 && !title.trimmingCharacters(in: .whitespaces).isEmpty
//    }
//
//    var confirmButtonTitle: String {
//        editingExpense != nil ? "Save Changes" : "Confirm Expense"
//    }
//
//    var sheetTitle: String {
//        editingExpense != nil ? "Edit Expense" : "Add Expense"
//    }
//
//    // MARK: - Load for editing
//    func load(expense: Expense) {
//        editingExpense   = expense
//        amountText       = String(format: "%.2f", expense.amount)
//        title            = expense.title
//        date             = expense.date
//        category         = expense.category
//        paymentMethod    = expense.paymentMethod
//        notes            = expense.notes
//        receiptImageData = expense.receiptImageData
//    }
//
//    // MARK: - Photo loading
//    @MainActor
//    func loadPhoto() async {
//        guard let item = selectedPhotoItem else { return }
//        if let data = try? await item.loadTransferable(type: Data.self) {
//            receiptImageData = data
//        }
//    }
//
//    // MARK: - Save / Update
//    /// Returns true on success, false if validation failed.
//    func save(context: ModelContext) -> Bool {
//
//        // 1. Amount must be positive
//        guard isValidAmount else {
//            validationMessage = "Please enter an amount greater than zero."
//            showValidationError = true
//            return false
//        }
//
//        // 2. Title is required (button is disabled until filled, but guard as safety net)
//        let resolvedTitle = title.trimmingCharacters(in: .whitespaces)
//        guard !resolvedTitle.isEmpty else {
//            validationMessage = "Please add a title for this expense."
//            showValidationError = true
//            return false
//        }
//
//        if let existing = editingExpense {
//            existing.title           = resolvedTitle
//            existing.amount          = amount
//            existing.date            = date
//            existing.category        = category
//            existing.paymentMethod   = paymentMethod
//            existing.notes           = notes
//            existing.receiptImageData = receiptImageData
//        } else {
//            let expense = Expense(
//                title: resolvedTitle,
//                amount: amount,
//                date: date,
//                category: category,
//                paymentMethod: paymentMethod,
//                notes: notes
//            )
//            expense.receiptImageData = receiptImageData
//            context.insert(expense)
//        }
//
//        try? context.save()
//        return true
//    }
//}



//
//  AddExpenseViewModel.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData
import PhotosUI

@Observable
final class AddExpenseViewModel {

    // MARK: - Form Fields
    var amountText: String = ""
    var title: String = ""
    var date: Date = .now
    var category: ExpenseCategory = .food
    var paymentMethod: PaymentMethod = .card
    var notes: String = ""
    var receiptImageData: Data? = nil

    // MARK: - UI State
    var showDatePicker: Bool = false
    var showAllCategories: Bool = false
    var selectedPhotoItem: PhotosPickerItem? = nil
    var isSaving: Bool = false

    // MARK: - Field-level validation errors (shown inline, not in alert)
    var amountError: String? = nil
    var titleError: String? = nil

    // MARK: - Edit mode
    var editingExpense: Expense? = nil

    // MARK: - Computed
    var amount: Double { Double(amountText) ?? 0 }

    var isValidAmount: Bool { amount > 0 }
    var isValidTitle: Bool  { !title.trimmingCharacters(in: .whitespaces).isEmpty }
    var canConfirm: Bool    { isValidAmount && isValidTitle }

    var confirmButtonTitle: String { editingExpense != nil ? "Save Changes" : "Confirm Expense" }
    var sheetTitle: String         { editingExpense != nil ? "Edit Expense"  : "Add Expense" }

    // MARK: - Validate and show inline errors
    // Called on confirm tap — returns true if all good, false if something is missing
    func validate() -> Bool {
        var valid = true

        if !isValidAmount {
            withAnimation {
                amountError = amount == 0
                    ? "Please enter an amount"
                    : "Amount must be greater than zero"
            }
            valid = false
        } else {
            amountError = nil
        }

        if !isValidTitle {
            withAnimation { titleError = "Please add a title" }
            valid = false
        } else {
            titleError = nil
        }

        return valid
    }

    // Clear error as user types
    func onAmountChanged() {
        if amount > 0 { withAnimation { amountError = nil } }
    }

    func onTitleChanged() {
        if !title.trimmingCharacters(in: .whitespaces).isEmpty {
            withAnimation { titleError = nil }
        }
    }

    // MARK: - Load for editing
    func load(expense: Expense) {
        editingExpense   = expense
        amountText       = String(format: "%.2f", expense.amount)
        title            = expense.title
        date             = expense.date
        category         = expense.category
        paymentMethod    = expense.paymentMethod
        notes            = expense.notes
        receiptImageData = expense.receiptImageData
    }

    // MARK: - Photo loading
    @MainActor
    func loadPhoto() async {
        guard let item = selectedPhotoItem else { return }
        if let data = try? await item.loadTransferable(type: Data.self) {
            receiptImageData = data
        }
    }

    // MARK: - Save
    func save(context: ModelContext) -> Bool {
        guard validate() else { return false }

        let resolvedTitle = title.trimmingCharacters(in: .whitespaces)

        if let existing = editingExpense {
            existing.title            = resolvedTitle
            existing.amount           = amount
            existing.date             = date
            existing.category         = category
            existing.paymentMethod    = paymentMethod
            existing.notes            = notes
            existing.receiptImageData = receiptImageData
        } else {
            let expense = Expense(
                title: resolvedTitle,
                amount: amount,
                date: date,
                category: category,
                paymentMethod: paymentMethod,
                notes: notes
            )
            expense.receiptImageData = receiptImageData
            context.insert(expense)
        }

        try? context.save()
        return true
    }
}
