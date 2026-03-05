//
//  NotificationService.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  NotificationService.swift
//  Expense Tracker
//

import UserNotifications
import Foundation

final class NotificationService {

    static let shared = NotificationService()
    private init() {}

    // MARK: - Permission
    func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    // MARK: - Daily Reminder
    func scheduleDailyReminder(hour: Int = 20, minute: Int = 0) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["dailyReminder"])

        let content = UNMutableNotificationContent()
        content.title = "SpendWise 💰"
        content.body = "Don't forget to log today's expenses!"
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour   = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "dailyReminder", content: content, trigger: trigger)

        center.add(request)
    }

    // MARK: - Weekly Summary
    func scheduleWeeklySummary() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["weeklySummary"])

        let content = UNMutableNotificationContent()
        content.title = "Weekly Spending Report"
        content.body  = "Tap to see how much you spent this week."
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.weekday = 2   // Monday
        dateComponents.hour    = 9
        dateComponents.minute  = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "weeklySummary", content: content, trigger: trigger)

        center.add(request)
    }

    // MARK: - Remove All
    func removeAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
