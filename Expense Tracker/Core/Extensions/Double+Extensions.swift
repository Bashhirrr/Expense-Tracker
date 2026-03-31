//
//  Double+Extensions.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//import Foundation
//
//extension Double {
//
//    /// "$2,450.00" using the user's preferred currency (defaults to USD)
//    func toCurrency(code: String = CurrencyManager.current) -> String {
//        let formatter = NumberFormatter()
//        formatter.numberStyle = .currency
//        formatter.currencyCode = code
//        formatter.maximumFractionDigits = 2
//        formatter.minimumFractionDigits = 2
//        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
//    }
//
//    /// "+$12.50" / "-$12.50"
//    func toSignedCurrency(code: String = CurrencyManager.current) -> String {
//        let prefix = self >= 0 ? "+" : ""
//        return prefix + toCurrency(code: code)
//    }
//
//    /// "12%"
//    func toPercent(decimals: Int = 0) -> String {
//        String(format: "%.\(decimals)f%%", self)
//    }
//}
//
//// MARK: - Currency Manager (simple wrapper around UserDefaults)
//enum CurrencyManager {
//    static var current: String {
//        get { UserDefaults.standard.string(forKey: "currencyCode") ?? "USD" }
//        set { UserDefaults.standard.set(newValue, forKey: "currencyCode") }
//    }
//}


//
//  Double+Extensions.swift
//  Expense Tracker
//

import Foundation

extension Double {

    /// "$2,450.00" using the user's preferred currency (defaults to USD)
    func toCurrency(code: String = CurrencyManager.current) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }

    /// "+$12.50" / "-$12.50"
    func toSignedCurrency(code: String = CurrencyManager.current) -> String {
        let prefix = self >= 0 ? "+" : ""
        return prefix + toCurrency(code: code)
    }

    /// "12%"
    func toPercent(decimals: Int = 0) -> String {
        String(format: "%.\(decimals)f%%", self)
    }
}

// MARK: - Currency Manager (simple wrapper around UserDefaults)
enum CurrencyManager {
    static var current: String {
        get { UserDefaults.standard.string(forKey: "currencyCode") ?? "USD" }
        set { UserDefaults.standard.set(newValue, forKey: "currencyCode") }
    }

    /// The currency symbol for the current code (e.g. "$", "£", "₦")
    static var symbol: String {
        let locale = Locale.availableIdentifiers
            .map { Locale(identifier: $0) }
            .first { $0.currency?.identifier == current }
        return locale?.currencySymbol ?? current
    }
}
