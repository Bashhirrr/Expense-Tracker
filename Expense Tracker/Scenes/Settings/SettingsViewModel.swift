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

//import SwiftUI
//import SwiftData
//
//@Observable
//final class SettingsViewModel {
//
//    // MARK: - Preferences (all persisted to UserDefaults)
//    var dailyReminderEnabled: Bool {
//        didSet {
//            UserDefaults.standard.set(dailyReminderEnabled, forKey: "dailyReminderEnabled")
//            if dailyReminderEnabled {
//                Task { await requestAndScheduleReminder() }
//            } else {
//                NotificationService.shared.removeAllNotifications()
//            }
//        }
//    }
//
//    var biometricEnabled: Bool {
//        didSet { UserDefaults.standard.set(biometricEnabled, forKey: "biometricEnabled") }
//    }
//
//    var iCloudSyncEnabled: Bool {
//        didSet { UserDefaults.standard.set(iCloudSyncEnabled, forKey: "iCloudSyncEnabled") }
//    }
//
//    // MARK: - UI State
//    var showCurrencyPicker = false
//    var showClearDataConfirm = false
//    var showExportSuccess = false
//    var showExportError = false
//    var exportedFile: ExportWrapper? = nil
//
//    // MARK: - Init
//    init() {
//        self.dailyReminderEnabled = UserDefaults.standard.bool(forKey: "dailyReminderEnabled")
//        self.biometricEnabled     = UserDefaults.standard.bool(forKey: "biometricEnabled")
//        self.iCloudSyncEnabled    = UserDefaults.standard.bool(forKey: "iCloudSyncEnabled")
//    }
//
//    // MARK: - Notification permission + schedule
//    @MainActor
//    func requestAndScheduleReminder() async {
//        let granted = await NotificationService.shared.requestPermission()
//        if granted {
//            NotificationService.shared.scheduleDailyReminder()
//            NotificationService.shared.scheduleWeeklySummary()
//        } else {
//            dailyReminderEnabled = false
//        }
//    }
//
//    // MARK: - CSV Export
//    func exportCSV(expenses: [Expense]) {
//        var csv = "Title,Amount,Category,Payment Method,Date,Notes\n"
//        let formatter = ISO8601DateFormatter()
//
//        for e in expenses.sorted(by: { $0.date > $1.date }) {
//            let row = [
//                e.title,
//                String(format: "%.2f", e.amount),
//                e.category.rawValue,
//                e.paymentMethod.rawValue,
//                formatter.string(from: e.date),
//                e.notes.replacingOccurrences(of: ",", with: ";")
//            ].joined(separator: ",")
//            csv += row + "\n"
//        }
//
//        let fileName = "SpendWise_Export_\(Date.now.formatted(.iso8601.year().month().day())).csv"
//        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
//
//        do {
//            try csv.write(to: url, atomically: true, encoding: .utf8)
//            exportedFile = ExportWrapper(url: url)
//            showExportSuccess = true
//        } catch {
//            showExportError = true
//        }
//    }
//
//    // MARK: - Clear all data
//    func clearAllData(context: ModelContext) {
//        try? context.delete(model: Expense.self)
//        try? context.save()
//    }
//
//    // MARK: - App version
//    var appVersion: String {
//        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
//        let build   = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
//        return "Version \(version) (Build \(build))"
//    }
//}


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
    var showExportError   = false
    var showImportSuccess = false
    var showImportError   = false
    var importedCount     = 0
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
    // Format: id,title,amount,category,payment_method,date_iso8601,notes
    // The id column allows re-importing without creating duplicates.
    func exportCSV(expenses: [Expense]) {
        let header = "id,title,amount,category,payment_method,date,notes"
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]

        let rows = expenses.sorted(by: { $0.date > $1.date }).map { e in
            [
                e.id.uuidString,
                csvEscape(e.title),
                String(format: "%.2f", e.amount),
                csvEscape(e.category.rawValue),
                csvEscape(e.paymentMethod.rawValue),
                formatter.string(from: e.date),
                csvEscape(e.notes)
            ].joined(separator: ",")
        }

        let csv = ([header] + rows).joined(separator: "\n")
        let fileName = "SpendWise_\(Date.now.formatted(.iso8601.year().month().day())).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
            exportedFile = ExportWrapper(url: url)
            showExportSuccess = true
        } catch {
            showExportError = true
        }
    }

    // Wrap field in quotes if it contains comma, quote, or newline
    private func csvEscape(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") {
            return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"\"") + "\""
        }
        return value
    }

    // MARK: - CSV Import
    func importCSV(url: URL, context: ModelContext) {
        guard let content = try? String(contentsOf: url, encoding: .utf8) else {
            showImportError = true; return
        }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]

        var lines = content.components(separatedBy: "\n").filter { !$0.isEmpty }
        guard !lines.isEmpty else { showImportError = true; return }

        // Skip header row
        lines.removeFirst()

        var imported = 0
        for line in lines {
            let fields = parseCSVLine(line)
            guard fields.count >= 6 else { continue }

            // fields: id, title, amount, category, payment_method, date, notes
            let title         = fields[1]
            guard let amount  = Double(fields[2]), amount > 0 else { continue }
            let categoryRaw   = fields[3]
            let methodRaw     = fields[4]
            let dateStr       = fields[5]
            let notes         = fields.count > 6 ? fields[6] : ""

            guard let date    = formatter.date(from: dateStr) else { continue }
            let category      = ExpenseCategory(rawValue: categoryRaw) ?? .other
            let method        = PaymentMethod(rawValue: methodRaw) ?? .card

            let expense = Expense(
                title: title.isEmpty ? category.rawValue : title,
                amount: amount,
                date: date,
                category: category,
                paymentMethod: method,
                notes: notes
            )
            context.insert(expense)
            imported += 1
        }

        try? context.save()
        importedCount = imported
        showImportSuccess = imported > 0
        if imported == 0 { showImportError = true }
    }

    // Parse a single CSV line respecting quoted fields
    private func parseCSVLine(_ line: String) -> [String] {
        var fields: [String] = []
        var current = ""
        var inQuotes = false
        var i = line.startIndex

        while i < line.endIndex {
            let c = line[i]
            if c == "\"" {
                if inQuotes && line.index(after: i) < line.endIndex && line[line.index(after: i)] == "\"" {
                    current.append("\"")
                    i = line.index(after: i)
                } else {
                    inQuotes.toggle()
                }
            } else if c == "," && !inQuotes {
                fields.append(current)
                current = ""
            } else {
                current.append(c)
            }
            i = line.index(after: i)
        }
        fields.append(current)
        return fields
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
