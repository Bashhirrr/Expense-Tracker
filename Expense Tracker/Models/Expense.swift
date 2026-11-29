//
//  Expense.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

import Foundation
import SwiftData

@Model
final class Expense {

    // MARK: - Properties
    // CloudKit sync requires every stored property to have a default value
    // (or be optional) and forbids unique constraints — keep it that way.
    var id: UUID = UUID()
    var title: String = ""
    var amount: Double = 0                     // always stored as positive
    var date: Date = Date.now
    var category: ExpenseCategory = ExpenseCategory.other
    var paymentMethod: PaymentMethod = PaymentMethod.cash
    var notes: String = ""

    /// Optional receipt photo. External storage keeps the database small and
    /// lets CloudKit sync it as an asset instead of inline record data.
    @Attribute(.externalStorage) var receiptImageData: Data?

    // MARK: - Init
    init(
        id: UUID = UUID(),
        title: String,
        amount: Double,
        date: Date = .now,
        category: ExpenseCategory,
        paymentMethod: PaymentMethod,
        notes: String = ""
    ) {
        self.id            = id
        self.title         = title
        self.amount        = abs(amount)
        self.date          = date
        self.category      = category
        self.paymentMethod = paymentMethod
        self.notes         = notes
    }
}

// MARK: - Convenience
extension Expense {
    var formattedAmount: String  { (-amount).toCurrency() }
    var displayAmount: String    { amount.toCurrency() }
}
