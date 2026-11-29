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

    var showCurrencyPicker = false
    var showClearDataConfirm = false
    var showSignOutConfirm = false
    var showDeleteAccountConfirm = false
    var showExportSuccess = false
    var showExportError = false
    var showImportSuccess = false
    var showImportError = false
    var importedCount = 0
    var exportedFile: ExportWrapper? = nil

    init() {
        self.dailyReminderEnabled = UserDefaults.standard.bool(forKey: "dailyReminderEnabled")
    }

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

    func exportCSV(expenses: [Expense]) {
        let header = "id,title,amount,category,payment_method,date,notes"
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        let rows = expenses.sorted(by: { $0.date > $1.date }).map { expense in
            [
                expense.id.uuidString,
                csvEscape(expense.title),
                String(format: "%.2f", expense.amount),
                csvEscape(expense.category.rawValue),
                csvEscape(expense.paymentMethod.rawValue),
                formatter.string(from: expense.date),
                csvEscape(expense.notes)
            ].joined(separator: ",")
        }

        let csv = ([header] + rows).joined(separator: "\n")
        let fileName = "SpendWise_\(Date.now.formatted(.iso8601.year().month().day())).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
            exportedFile = ExportWrapper(url: url)
            showExportSuccess = true
            showExportError = false
        } catch {
            showExportError = true
            showExportSuccess = false
        }
    }

    private func csvEscape(_ value: String) -> String {
        let escaped = value.replacingOccurrences(of: "\"", with: "\"\"")
        if escaped.contains(",") || escaped.contains("\"") || escaped.contains("\n") {
            return "\"\(escaped)\""
        }
        return escaped
    }

    func importCSV(url: URL, context: ModelContext) {
        let accessedSecurityScoped = url.startAccessingSecurityScopedResource()
        defer {
            if accessedSecurityScoped {
                url.stopAccessingSecurityScopedResource()
            }
        }

        guard let content = try? String(contentsOf: url, encoding: .utf8) else {
            showImportState(imported: 0, failed: true)
            return
        }

        let rows = parseCSV(content: content)
        guard rows.count > 1 else {
            showImportState(imported: 0, failed: true)
            return
        }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let fallbackFormatter = ISO8601DateFormatter()
        fallbackFormatter.formatOptions = [.withInternetDateTime]

        let existingExpenses = (try? context.fetch(FetchDescriptor<Expense>())) ?? []
        var existingIDs = Set(existingExpenses.map(\.id))
        var imported = 0

        let normalizedHeader = rows[0].map { normalizeCSVHeader($0) }
        let headerIndex = Dictionary(uniqueKeysWithValues: normalizedHeader.enumerated().map { ($0.element, $0.offset) })

        for fields in rows.dropFirst() {
            guard let parsedExpense = parseExpenseRow(
                fields: fields,
                headerIndex: headerIndex,
                formatter: formatter,
                fallbackFormatter: fallbackFormatter
            ) else { continue }

            let id = parsedExpense.id
            guard !existingIDs.contains(id) else { continue }

            let expense = Expense(
                id: id,
                title: parsedExpense.title.isEmpty ? parsedExpense.category.rawValue : parsedExpense.title,
                amount: parsedExpense.amount,
                date: parsedExpense.date,
                category: parsedExpense.category,
                paymentMethod: parsedExpense.paymentMethod,
                notes: parsedExpense.notes
            )

            context.insert(expense)
            existingIDs.insert(id)
            imported += 1
        }

        if imported > 0 {
            try? context.save()
        }

        showImportState(imported: imported, failed: imported == 0)
    }

    private func showImportState(imported: Int, failed: Bool) {
        importedCount = imported
        showImportSuccess = imported > 0
        showImportError = failed
    }

    private func parseExpenseRow(
        fields: [String],
        headerIndex: [String: Int],
        formatter: ISO8601DateFormatter,
        fallbackFormatter: ISO8601DateFormatter
    ) -> ParsedExpenseRow? {
        let hasIDColumn = headerIndex["id"] != nil

        let id: UUID
        if let idIndex = headerIndex["id"],
           let parsedID = value(at: idIndex, in: fields).flatMap(UUID.init(uuidString:)) {
            id = parsedID
        } else if hasIDColumn {
            return nil
        } else {
            id = UUID()
        }

        guard
            let title = value(for: ["title"], fields: fields, headerIndex: headerIndex),
            let amountString = value(for: ["amount"], fields: fields, headerIndex: headerIndex),
            let amount = Double(amountString),
            amount > 0,
            let categoryRaw = value(for: ["category"], fields: fields, headerIndex: headerIndex),
            let paymentMethodRaw = value(for: ["payment_method", "payment method"], fields: fields, headerIndex: headerIndex),
            let dateString = value(for: ["date"], fields: fields, headerIndex: headerIndex)
        else {
            return nil
        }

        guard let date = formatter.date(from: dateString) ?? fallbackFormatter.date(from: dateString) else {
            return nil
        }

        let notes = value(for: ["notes"], fields: fields, headerIndex: headerIndex) ?? ""

        return ParsedExpenseRow(
            id: id,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            amount: amount,
            date: date,
            category: ExpenseCategory(rawValue: categoryRaw) ?? .other,
            paymentMethod: PaymentMethod(rawValue: paymentMethodRaw) ?? .card,
            notes: notes
        )
    }

    private func normalizeCSVHeader(_ value: String) -> String {
        value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
    }

    private func value(for keys: [String], fields: [String], headerIndex: [String: Int]) -> String? {
        for key in keys {
            if let index = headerIndex[key], let value = value(at: index, in: fields) {
                return value
            }
        }
        return nil
    }

    private func value(at index: Int, in fields: [String]) -> String? {
        guard fields.indices.contains(index) else { return nil }
        return fields[index]
    }

    private func parseCSV(content: String) -> [[String]] {
        var rows: [[String]] = []
        var row: [String] = []
        var field = ""
        var inQuotes = false
        var index = content.startIndex

        while index < content.endIndex {
            let character = content[index]

            if character == "\"" {
                let nextIndex = content.index(after: index)
                if inQuotes && nextIndex < content.endIndex && content[nextIndex] == "\"" {
                    field.append("\"")
                    index = nextIndex
                } else {
                    inQuotes.toggle()
                }
            } else if character == "," && !inQuotes {
                row.append(field)
                field = ""
            } else if character == "\n" && !inQuotes {
                row.append(field)
                if !row.allSatisfy(\.isEmpty) {
                    rows.append(row)
                }
                row = []
                field = ""
            } else if character == "\r" && !inQuotes {
                // Ignore CR so CRLF files still parse correctly.
            } else {
                field.append(character)
            }

            index = content.index(after: index)
        }

        row.append(field)
        if !row.allSatisfy(\.isEmpty) {
            rows.append(row)
        }

        return rows
    }

    func clearAllData(context: ModelContext) {
        try? context.delete(model: Expense.self)
        try? context.save()
    }

    /// Deletes the person's expenses, reminders and account credentials, then signs out.
    func deleteAccount(authManager: AuthManager, dataStore: DataStore) {
        dataStore.deleteAllExpenses()
        NotificationService.shared.removeAllNotifications()
        UserDefaults.standard.set(false, forKey: "dailyReminderEnabled")
        authManager.deleteAccount()
    }

    var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(version) (Build \(build))"
    }
}

private struct ParsedExpenseRow {
    let id: UUID
    let title: String
    let amount: Double
    let date: Date
    let category: ExpenseCategory
    let paymentMethod: PaymentMethod
    let notes: String
}
