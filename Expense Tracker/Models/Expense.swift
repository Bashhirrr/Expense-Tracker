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
    var id: UUID
    var title: String
    var amount: Double          // always stored as positive
    var date: Date
    var category: ExpenseCategory
    var paymentMethod: PaymentMethod
    var notes: String
    var receiptImageData: Data?  // optional receipt photo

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
