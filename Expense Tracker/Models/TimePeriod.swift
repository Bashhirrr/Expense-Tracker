//
//  TimePeriod.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  TimePeriod.swift
//  Expense Tracker
//

import Foundation

enum TimePeriod: String, CaseIterable, Identifiable {
    case all       = "All"
    case today     = "Today"
    case thisWeek  = "This Week"
    case thisMonth = "This Month"
    case last3Months = "3 Months"
    case thisYear  = "This Year"

    var id: String { rawValue }

    var dateRange: (start: Date, end: Date)? {
        let cal = Calendar.current
        let now = Date.now
        switch self {
        case .all:
            return nil
        case .today:
            return (cal.startOfDay(for: now), now)
        case .thisWeek:
            let start = cal.dateInterval(of: .weekOfYear, for: now)?.start ?? now
            return (start, now)
        case .thisMonth:
            let start = cal.dateInterval(of: .month, for: now)?.start ?? now
            return (start, now)
        case .last3Months:
            let start = cal.date(byAdding: .month, value: -3, to: now) ?? now
            return (start, now)
        case .thisYear:
            let start = cal.dateInterval(of: .year, for: now)?.start ?? now
            return (start, now)
        }
    }
}
