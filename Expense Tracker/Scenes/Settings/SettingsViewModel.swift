//
//  SettingsViewModel.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  SettingsViewModel.swift
//  Expense Tracker
//
//
//  SettingsViewModel.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData

@Observable
final class SettingsViewModel {

    // MARK: - Preferences (all persisted to UserDefaults)
    var dailyReminderEnabled: Bool {
        didSet {
            UserDefaults.standard.set(dailyReminderEnabled, forKey: "dailyReminderEnabled")
            if dailyReminderEnabled {
                Task { await requestAndScheduleReminder() }
            } else {
                NotificationService.shared.removeAllNotifications()
            }
        }
    }

    var biometricEnabled: Bool {
        didSet { UserDefaults.standard.set(biometricEnabled, forKey: "biometricEnabled") }
    }

    var iCloudSyncEnabled: Bool {
        didSet { UserDefaults.standard.set(iCloudSyncEnabled, forKey: "iCloudSyncEnabled") }
    }

    // MARK: - UI State
    var showCurrencyPicker = false
    var showClearDataConfirm = false
    var showExportSuccess = false
    var showExportError = false
    var exportedFile: ExportWrapper? = nil

    // MARK: - Init
    init() {
        self.dailyReminderEnabled = UserDefaults.standard.bool(forKey: "dailyReminderEnabled")
        self.biometricEnabled     = UserDefaults.standard.bool(forKey: "biometricEnabled")
        self.iCloudSyncEnabled    = UserDefaults.standard.bool(forKey: "iCloudSyncEnabled")
    }

    // MARK: - Notification permission + schedule
    @MainActor
    func requestAndScheduleReminder() async {
        let granted = await NotificationService.shared.requestPermission()
        if granted {
            NotificationService.shared.scheduleDailyReminder()
            NotificationService.shared.scheduleWeeklySummary()
        } else {
            dailyReminderEnabled = false
        }
    }

    // MARK: - CSV Export
    func exportCSV(expenses: [Expense]) {
        var csv = "Title,Amount,Category,Payment Method,Date,Notes\n"
        let formatter = ISO8601DateFormatter()

        for e in expenses.sorted(by: { $0.date > $1.date }) {
            let row = [
                e.title,
                String(format: "%.2f", e.amount),
                e.category.rawValue,
                e.paymentMethod.rawValue,
                formatter.string(from: e.date),
                e.notes.replacingOccurrences(of: ",", with: ";")
            ].joined(separator: ",")
            csv += row + "\n"
        }

        let fileName = "SpendWise_Export_\(Date.now.formatted(.iso8601.year().month().day())).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
            exportedFile = ExportWrapper(url: url)
            showExportSuccess = true
        } catch {
            showExportError = true
        }
    }

    // MARK: - Clear all data
    func clearAllData(context: ModelContext) {
        try? context.delete(model: Expense.self)
        try? context.save()
    }

    // MARK: - App version
    var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build   = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(version) (Build \(build))"
    }
}
