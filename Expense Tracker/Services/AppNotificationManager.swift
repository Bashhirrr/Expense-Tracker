//
//  AppNotificationManager.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 24/03/2026.
//

//
//  AppNotificationManager.swift
//  Expense Tracker
//
//  Manages in-app notification items shown in the bell dropdown on the dashboard.
//  Separate from push notifications (NotificationService).
//

import SwiftUI

// MARK: - In-app notification model
struct AppNotification: Identifiable, Codable {
    let id: UUID
    let type: NotificationType
    let title: String
    let body: String
    let date: Date
    var isRead: Bool

    init(type: NotificationType, title: String, body: String, date: Date = .now) {
        self.id    = UUID()
        self.type  = type
        self.title = title
        self.body  = body
        self.date  = date
        self.isRead = false
    }
}

enum NotificationType: String, Codable {
    case weeklySummary   // weekly spend recap
    case spendingAlert   // spending up vs last month
    case streakReminder  // logging streak
    case milestone       // first expense, etc
}

// MARK: - Manager
@Observable
final class AppNotificationManager {

    static let shared = AppNotificationManager()

    var notifications: [AppNotification] = []

    var unreadCount: Int { notifications.filter { !$0.isRead }.count }
    var hasUnread: Bool { unreadCount > 0 }

    private let storageKey = "appNotifications"

    private init() { load() }

    // MARK: - Generate notifications from expenses
    func refresh(expenses: [Expense]) {
        var fresh: [AppNotification] = []

        let cal = Calendar.current
        let now = Date.now

        // 1. Weekly summary — generate every Monday
        if cal.component(.weekday, from: now) == 2 {
            let weekAgo = cal.date(byAdding: .day, value: -7, to: now)!
            let weekExpenses = expenses.filter { $0.date >= weekAgo }
            let total = weekExpenses.reduce(0) { $0 + $1.amount }
            if total > 0 && !alreadyHasToday(type: .weeklySummary) {
                fresh.append(AppNotification(
                    type: .weeklySummary,
                    title: "Weekly Summary",
                    body: "You spent \(total.toCurrency()) across \(weekExpenses.count) transactions this week."
                ))
            }
        }

        // 2. Spending alert — if this month > last month by 20%+
        let thisMonth = expenses.filter { cal.isDate($0.date, equalTo: now, toGranularity: .month) }
        let lastMonthDate = cal.date(byAdding: .month, value: -1, to: now)!
        let lastMonth = expenses.filter { cal.isDate($0.date, equalTo: lastMonthDate, toGranularity: .month) }
        let thisTotal = thisMonth.reduce(0) { $0 + $1.amount }
        let lastTotal = lastMonth.reduce(0) { $0 + $1.amount }

        if lastTotal > 0 && thisTotal > lastTotal * 1.2 && !alreadyHasToday(type: .spendingAlert) {
            let pct = Int(((thisTotal - lastTotal) / lastTotal) * 100)
            fresh.append(AppNotification(
                type: .spendingAlert,
                title: "Spending Up \(pct)%",
                body: "You've spent \(thisTotal.toCurrency()) this month vs \(lastTotal.toCurrency()) last month."
            ))
        }

        // 3. Streak reminder — if no expense logged today
        let hasToday = expenses.contains { cal.isDateInToday($0.date) }
        if !hasToday && cal.component(.hour, from: now) >= 19 && !alreadyHasToday(type: .streakReminder) {
            fresh.append(AppNotification(
                type: .streakReminder,
                title: "Don't Break Your Streak",
                body: "You haven't logged any expenses today. Add one to keep your streak going."
            ))
        }

        // 4. Milestone — first expense ever
        if expenses.count == 1 && !notifications.contains(where: { $0.type == .milestone }) {
            fresh.append(AppNotification(
                type: .milestone,
                title: "First Expense Logged! 🎉",
                body: "Great start! Keep tracking to see your spending insights."
            ))
        }

        if !fresh.isEmpty {
            notifications.insert(contentsOf: fresh, at: 0)
            save()
        }
    }

    // MARK: - Mark read
    func markAllRead() {
        notifications.indices.forEach { notifications[$0].isRead = true }
        save()
    }

    func markRead(_ id: UUID) {
        if let i = notifications.firstIndex(where: { $0.id == id }) {
            notifications[i].isRead = true
            save()
        }
    }

    func clear() {
        notifications.removeAll()
        save()
    }

    // MARK: - Persistence
    private func save() {
        if let data = try? JSONEncoder().encode(notifications) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode([AppNotification].self, from: data)
        else { return }
        notifications = saved
    }

    private func alreadyHasToday(type: NotificationType) -> Bool {
        notifications.contains {
            $0.type == type && Calendar.current.isDateInToday($0.date)
        }
    }
}

// MARK: - Environment key
private struct AppNotificationManagerKey: EnvironmentKey {
    static let defaultValue = AppNotificationManager.shared
}

extension EnvironmentValues {
    var notificationManager: AppNotificationManager {
        get { self[AppNotificationManagerKey.self] }
        set { self[AppNotificationManagerKey.self] = newValue }
    }
}
