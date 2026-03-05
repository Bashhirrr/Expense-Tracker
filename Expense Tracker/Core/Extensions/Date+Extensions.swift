//
//  Date+Extensions.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//


import Foundation

extension Date {

    // MARK: - Display Helpers

    /// "Today", "Yesterday", or "Mon, 24 Oct"
    var sectionTitle: String {
        if Calendar.current.isDateInToday(self)     { return "Today" }
        if Calendar.current.isDateInYesterday(self) { return "Yesterday" }
        return formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
    }

    /// "10:45 AM"
    var shortTime: String {
        formatted(.dateTime.hour().minute())
    }

    /// "Oct 24, 2023 • 10:30 AM"
    var fullDateTime: String {
        formatted(.dateTime.month(.abbreviated).day().year().hour().minute())
    }

    /// "Today, Oct 24"
    var addExpenseDisplay: String {
        if Calendar.current.isDateInToday(self) {
            return "Today, " + formatted(.dateTime.month(.abbreviated).day())
        }
        return formatted(.dateTime.month(.abbreviated).day().year())
    }

    /// "Jan", "Feb" … "Dec"
    var shortMonthName: String {
        formatted(.dateTime.month(.abbreviated))
    }

    var monthYear: String {
        formatted(.dateTime.month(.wide).year())
    }

    /// Start of the current month
    static var startOfMonth: Date {
        Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now
    }

    /// Same month comparison
    func isSameMonth(as other: Date) -> Bool {
        Calendar.current.isDate(self, equalTo: other, toGranularity: .month)
    }
}
