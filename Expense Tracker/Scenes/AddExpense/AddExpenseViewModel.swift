//
//  AddExpenseViewModel.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.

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
        guard let data = try? await item.loadTransferable(type: Data.self) else { return }
        receiptImageData = Self.compressedReceipt(from: data) ?? data
    }

    /// Downscales to max 1600px and re-encodes as JPEG so receipts stay small
    /// (full-res photos can be 5–10 MB, which is slow to sync to iCloud).
    private static func compressedReceipt(from data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }

        let maxDimension: CGFloat = 1600
        let longest = max(image.size.width, image.size.height)
        let scale = min(1, maxDimension / longest)
        let targetSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        return resized.jpegData(compressionQuality: 0.7)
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
