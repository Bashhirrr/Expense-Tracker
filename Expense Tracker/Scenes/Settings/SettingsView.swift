//
//  SettingsView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 18/02/2026.
//


//
//  SettingsView.swift
//  Expense Tracker
//

//import SwiftUI
//import SwiftData
//
//struct SettingsView: View {
//
//    @Query private var expenses: [Expense]
//    @Environment(\.modelContext) private var context
//    @Environment(\.themeManager) var themeManager
//
//    @State private var vm = SettingsViewModel()
//    @Environment(\.authManager) var authManager
//    @State private var showThemePicker = false
//    @State private var showSignOutConfirm = false
//
//    private var theme: AppTheme { themeManager.current }
//
//    var body: some View {
//        ZStack {
//            theme.backgroundPrimary.ignoresSafeArea()
//
//            ScrollView(showsIndicators: false) {
//                VStack(spacing: 28) {
//
//                    // Header
//                    HStack {
//                        Text("Settings")
//                            .font(.system(size: 26, weight: .bold, design: .rounded))
//                            .foregroundStyle(theme.textPrimary)
//                        Spacer()
//                    }
//                    .padding(.horizontal, 16)
//                    .padding(.top, 8)
//
//                    // MARK: Appearance
//                    settingsSection(title: "Appearance") {
//                        // Theme picker row
//                        Button(action: { showThemePicker = true }) {
//                            SettingsRow(
//                                icon: "paintpalette.fill",
//                                iconColor: theme.accent,
//                                title: "App Theme",
//                                trailing: {
//                                    HStack(spacing: 6) {
//                                        Circle()
//                                            .fill(theme.accent)
//                                            .frame(width: 12, height: 12)
//                                        Text(themeManager.current.rawValue)
//                                            .font(.subheadline)
//                                            .foregroundStyle(theme.textSecondary)
//                                        Image(systemName: "chevron.right")
//                                            .font(.caption.weight(.semibold))
//                                            .foregroundStyle(theme.textTertiary)
//                                    }
//                                }
//                            )
//                        }
//                        .buttonStyle(.plain)
//                    }
//
//                    // MARK: Data Management
//                    settingsSection(title: "Data Management") {
//                        // Export CSV
//                        Button(action: { vm.exportCSV(expenses: expenses) }) {
//                            SettingsRow(
//                                icon: "tablecells",
//                                iconColor: Color(hex: "2196F3"),
//                                title: "Export CSV Report",
//                                trailing: {
//                                    Image(systemName: "chevron.right")
//                                        .font(.caption.weight(.semibold))
//                                        .foregroundStyle(theme.textTertiary)
//                                }
//                            )
//                        }
//                        .buttonStyle(.plain)
//
//                        Divider()
//                            .background(theme.border)
//                            .padding(.leading, 58)
//
//                        // iCloud Sync (toggle — note: requires CloudKit entitlement to actually function)
//                        SettingsRow(
//                            icon: "icloud.fill",
//                            iconColor: Color(hex: "0EA5E9"),
//                            title: "iCloud Sync",
//                            subtitle: "Requires iCloud sign-in",
//                            trailing: {
//                                Toggle("", isOn: $vm.iCloudSyncEnabled)
//                                    .tint(theme.accent)
//                                    .labelsHidden()
//                            }
//                        )
//                    }
//
//                    // MARK: Preferences
//                    settingsSection(title: "Preferences") {
//                        // Primary Currency
//                        Button(action: { vm.showCurrencyPicker = true }) {
//                            SettingsRow(
//                                icon: "dollarsign.circle.fill",
//                                iconColor: Color(hex: "4CAF50"),
//                                title: "Primary Currency",
//                                trailing: {
//                                    HStack(spacing: 6) {
//                                        Text(CurrencyManager.current)
//                                            .font(.subheadline)
//                                            .foregroundStyle(theme.textSecondary)
//                                        Image(systemName: "chevron.right")
//                                            .font(.caption.weight(.semibold))
//                                            .foregroundStyle(theme.textTertiary)
//                                    }
//                                }
//                            )
//                        }
//                        .buttonStyle(.plain)
//
//                        Divider()
//                            .background(theme.border)
//                            .padding(.leading, 58)
//
//                        // Daily Reminders
//                        SettingsRow(
//                            icon: "bell.fill",
//                            iconColor: Color(hex: "FF9800"),
//                            title: "Daily Reminders",
//                            subtitle: "Remind me to log expenses",
//                            trailing: {
//                                Toggle("", isOn: $vm.dailyReminderEnabled)
//                                    .tint(theme.accent)
//                                    .labelsHidden()
//                            }
//                        )
//
//                        Divider()
//                            .background(theme.border)
//                            .padding(.leading, 58)
//
//                        // Biometric Security
//                        SettingsRow(
//                            icon: "faceid",
//                            iconColor: Color(hex: "9B59B6"),
//                            title: "Biometric Security",
//                            subtitle: "Lock app with Face ID / Touch ID",
//                            trailing: {
//                                Toggle("", isOn: $vm.biometricEnabled)
//                                    .tint(theme.accent)
//                                    .labelsHidden()
//                            }
//                        )
//                    }
//
//                    // MARK: Danger Zone
//                    settingsSection(title: "Danger Zone") {
//                        Button(action: { vm.showClearDataConfirm = true }) {
//                            SettingsRow(
//                                icon: "trash.fill",
//                                iconColor: Color(hex: "FF5252"),
//                                title: "Clear All Data",
//                                subtitle: "Permanently delete all expenses",
//                                trailing: {
//                                    Image(systemName: "chevron.right")
//                                        .font(.caption.weight(.semibold))
//                                        .foregroundStyle(theme.textTertiary)
//                                }
//                            )
//                        }
//                        .buttonStyle(.plain)
//                    }
//
//                    // MARK: Account
//                    settingsSection(title: "Account") {
//                        Button(action: { showSignOutConfirm = true }) {
//                            SettingsRow(
//                                icon: "rectangle.portrait.and.arrow.right",
//                                iconColor: Color(hex: "FF5252"),
//                                title: authManager.currentUser?.isGuest == true ? "Exit Guest Mode" : "Sign Out",
//                                subtitle: authManager.currentUser?.email,
//                                trailing: {
//                                    Image(systemName: "chevron.right")
//                                        .font(.caption.weight(.semibold))
//                                        .foregroundStyle(theme.textTertiary)
//                                }
//                            )
//                        }
//                        .buttonStyle(.plain)
//                    }
//
//                    // MARK: About SpendWise
//                    settingsSection(title: "About SpendWise") {
//                        // Rate App
//                        Button(action: rateApp) {
//                            SettingsRow(
//                                icon: "star.fill",
//                                iconColor: Color(hex: "F0C040"),
//                                title: "Rate App",
//                                trailing: {
//                                    Image(systemName: "arrow.up.right.square")
//                                        .font(.system(size: 14))
//                                        .foregroundStyle(theme.textTertiary)
//                                }
//                            )
//                        }
//                        .buttonStyle(.plain)
//
//                        Divider()
//                            .background(theme.border)
//                            .padding(.leading, 58)
//
//                        // Help & Support
//                        Button(action: { }) {
//                            SettingsRow(
//                                icon: "questionmark.circle.fill",
//                                iconColor: Color(hex: "607D8B"),
//                                title: "Help & Support",
//                                trailing: {
//                                    Image(systemName: "chevron.right")
//                                        .font(.caption.weight(.semibold))
//                                        .foregroundStyle(theme.textTertiary)
//                                }
//                            )
//                        }
//                        .buttonStyle(.plain)
//                    }
//
//                    // MARK: Version + Legal
//                    VStack(spacing: 6) {
//                        Text(vm.appVersion)
//                            .font(.caption)
//                            .foregroundStyle(theme.textTertiary)
//
//                        HStack(spacing: 16) {
//                            Button("Privacy Policy") { }
//                                .font(.caption)
//                                .foregroundStyle(theme.textTertiary)
//                            Text("·")
//                                .foregroundStyle(theme.textTertiary)
//                            Button("Terms of Service") { }
//                                .font(.caption)
//                                .foregroundStyle(theme.textTertiary)
//                        }
//                    }
//                    .frame(maxWidth: .infinity)
//                    .padding(.vertical, 8)
//
//                    Spacer().frame(height: 20)
//                }
//            }
//        }
//        .navigationBarHidden(true)
//
//        // MARK: - Sheets & Modals
//        .sheet(isPresented: $showThemePicker) {
//            ThemePickerSheet()
//        }
//        .sheet(isPresented: $vm.showCurrencyPicker) {
//            CurrencyPickerSheet()
//        }
//        .sheet(item: $vm.exportedFile) { wrapper in
//            ShareSheet(url: wrapper.url)
//                .presentationDetents([.medium, .large])
//        }
//        .confirmationDialog(
//            "Clear All Data?",
//            isPresented: $vm.showClearDataConfirm,
//            titleVisibility: .visible
//        ) {
//            Button("Delete Everything", role: .destructive) {
//                vm.clearAllData(context: context)
//            }
//            Button("Cancel", role: .cancel) {}
//        } message: {
//            Text("This will permanently delete all your expenses. This cannot be undone.")
//        }
//        .confirmationDialog(
//            authManager.currentUser?.isGuest == true ? "Exit Guest Mode?" : "Sign Out?",
//            isPresented: $showSignOutConfirm,
//            titleVisibility: .visible
//        ) {
//            Button(authManager.currentUser?.isGuest == true ? "Exit Guest Mode" : "Sign Out",
//                   role: .destructive) {
//                authManager.signOut()
//            }
//            Button("Cancel", role: .cancel) {}
//        } message: {
//            Text(authManager.currentUser?.isGuest == true
//                 ? "You will lose any unsaved guest data."
//                 : "You will be returned to the login screen.")
//        }
//        .overlay {
//            if vm.showExportSuccess {
//                toastView(message: "CSV ready to share!", icon: "checkmark.circle.fill", color: theme.positive)
//            }
//            if vm.showExportError {
//                toastView(message: "Export failed. Try again.", icon: "xmark.circle.fill", color: theme.negative)
//            }
//        }
//    }
//
//    // MARK: - Section Builder
//    private func settingsSection<Content: View>(
//        title: String,
//        @ViewBuilder content: () -> Content
//    ) -> some View {
//        VStack(alignment: .leading, spacing: 10) {
//            Text(title.uppercased())
//                .font(.caption.weight(.semibold))
//                .foregroundStyle(theme.textTertiary)
//                .kerning(1.0)
//                .padding(.horizontal, 16)
//
//            VStack(spacing: 0) {
//                content()
//            }
//            .background(
//                RoundedRectangle(cornerRadius: 16, style: .continuous)
//                    .fill(theme.backgroundCard)
//                    .overlay(
//                        RoundedRectangle(cornerRadius: 16, style: .continuous)
//                            .strokeBorder(theme.border, lineWidth: 1)
//                    )
//            )
//            .padding(.horizontal, 16)
//        }
//    }
//
//    // MARK: - Toast
//    private func toastView(message: String, icon: String, color: Color) -> some View {
//        VStack {
//            Spacer()
//            HStack(spacing: 10) {
//                Image(systemName: icon).foregroundStyle(color)
//                Text(message)
//                    .font(.subheadline.weight(.semibold))
//                    .foregroundStyle(theme.textPrimary)
//            }
//            .padding(.horizontal, 20)
//            .padding(.vertical, 14)
//            .background(
//                Capsule()
//                    .fill(theme.backgroundCard)
//                    .shadow(color: .black.opacity(0.25), radius: 12, y: 4)
//            )
//            .padding(.bottom, 100)
//            .onAppear {
//                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
//                    withAnimation {
//                        vm.showExportSuccess = false
//                        vm.showExportError   = false
//                    }
//                }
//            }
//            .transition(.move(edge: .bottom).combined(with: .opacity))
//        }
//        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: vm.showExportSuccess)
//    }
//
//    private func rateApp() {
//        if let url = URL(string: "itms-apps://itunes.apple.com/app/idYOUR_APP_ID?action=write-review") {
//            UIApplication.shared.open(url)
//        }
//    }
//}
//
//// MARK: - SettingsRow
//struct SettingsRow<Trailing: View>: View {
//    let icon: String
//    let iconColor: Color
//    let title: String
//    var subtitle: String? = nil
//    @ViewBuilder let trailing: () -> Trailing
//
//    @Environment(\.themeManager) var themeManager
//
//    var body: some View {
//        let theme = themeManager.current
//        HStack(spacing: 14) {
//            // Icon
//            ZStack {
//                RoundedRectangle(cornerRadius: 9, style: .continuous)
//                    .fill(iconColor.opacity(0.15))
//                    .frame(width: 36, height: 36)
//                Image(systemName: icon)
//                    .font(.system(size: 15))
//                    .foregroundStyle(iconColor)
//            }
//
//            // Title + subtitle
//            VStack(alignment: .leading, spacing: 2) {
//                Text(title)
//                    .font(.subheadline.weight(.medium))
//                    .foregroundStyle(theme.textPrimary)
//                if let subtitle {
//                    Text(subtitle)
//                        .font(.caption)
//                        .foregroundStyle(theme.textTertiary)
//                }
//            }
//
//            Spacer()
//
//            trailing()
//        }
//        .padding(.horizontal, 16)
//        .padding(.vertical, 14)
//    }
//}
//
//// MARK: - Theme Picker Sheet
//struct ThemePickerSheet: View {
//    @Environment(\.themeManager) var themeManager
//    @Environment(\.dismiss) var dismiss
//
//    var body: some View {
//        let theme = themeManager.current
//        NavigationStack {
//            ZStack {
//                theme.backgroundPrimary.ignoresSafeArea()
//
//                VStack(spacing: 16) {
//                    ForEach(AppTheme.allCases) { t in
//                        Button(action: {
//                            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
//                                themeManager.current = t
//                            }
//                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { dismiss() }
//                        }) {
//                            HStack(spacing: 16) {
//                                // App icon preview
//                                Image(uiImage: UIImage(named: iconName(for: t)) ?? UIImage())
//                                    .resizable()
//                                    .scaledToFill()
//                                    .frame(width: 56, height: 56)
//                                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
//                                    .overlay(
//                                        RoundedRectangle(cornerRadius: 13, style: .continuous)
//                                            .strokeBorder(
//                                                themeManager.current == t ? t.accent : Color.clear,
//                                                lineWidth: 2.5
//                                            )
//                                    )
//
//                                VStack(alignment: .leading, spacing: 4) {
//                                    Text(t.rawValue)
//                                        .font(.headline)
//                                        .foregroundStyle(theme.textPrimary)
//                                    Text(themeAccentHex(t))
//                                        .font(.caption)
//                                        .foregroundStyle(theme.textSecondary)
//                                }
//
//                                Spacer()
//
//                                if themeManager.current == t {
//                                    Image(systemName: "checkmark.circle.fill")
//                                        .font(.system(size: 22))
//                                        .foregroundStyle(t.accent)
//                                }
//                            }
//                            .padding(16)
//                            .background(
//                                RoundedRectangle(cornerRadius: 16, style: .continuous)
//                                    .fill(theme.backgroundCard)
//                                    .overlay(
//                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
//                                            .strokeBorder(
//                                                themeManager.current == t ? t.accent.opacity(0.5) : theme.border,
//                                                lineWidth: 1
//                                            )
//                                    )
//                            )
//                        }
//                        .buttonStyle(.plain)
//                    }
//
//                    Spacer()
//                }
//                .padding(16)
//            }
//            .navigationTitle("Choose Theme")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .topBarTrailing) {
//                    Button("Done") { dismiss() }
//                        .foregroundStyle(theme.accent)
//                }
//            }
//        }
//        .preferredColorScheme(.dark)
//        .presentationDetents([.medium, .large])
//    }
//
//    private func themeAccentHex(_ t: AppTheme) -> String {
//        switch t {
//        case .emerald:  return "Emerald green · Default icon"
//        case .gold:     return "Warm gold · Ruby icon"
//        case .ocean:    return "Ocean blue · Sapphire icon"
//        case .midnight: return "Midnight purple · Amethyst icon"
//        }
//    }
//
//    private func iconName(for t: AppTheme) -> String {
//        switch t {
//        case .emerald:  return "AppIcon"
//        case .gold:     return "AppIcon-Ruby"
//        case .ocean:    return "AppIcon-Sapphire"
//        case .midnight: return "AppIcon-Amethyst"
//        }
//    }
//}
//
//// MARK: - Currency Picker Sheet
//struct CurrencyPickerSheet: View {
//    @Environment(\.themeManager) var themeManager
//    @Environment(\.dismiss) var dismiss
//    @State private var search = ""
//
//    private let currencies: [(code: String, name: String, symbol: String)] = [
//        ("USD", "US Dollar", "$"),
//        ("EUR", "Euro", "€"),
//        ("GBP", "British Pound", "£"),
//        ("NGN", "Nigerian Naira", "₦"),
//        ("JPY", "Japanese Yen", "¥"),
//        ("CAD", "Canadian Dollar", "CA$"),
//        ("AUD", "Australian Dollar", "A$"),
//        ("CHF", "Swiss Franc", "Fr"),
//        ("CNY", "Chinese Yuan", "¥"),
//        ("INR", "Indian Rupee", "₹"),
//        ("BRL", "Brazilian Real", "R$"),
//        ("MXN", "Mexican Peso", "MX$"),
//        ("ZAR", "South African Rand", "R"),
//        ("AED", "UAE Dirham", "د.إ"),
//        ("KES", "Kenyan Shilling", "KSh"),
//        ("GHS", "Ghanaian Cedi", "₵"),
//    ]
//
//    private var filtered: [(code: String, name: String, symbol: String)] {
//        guard !search.isEmpty else { return currencies }
//        return currencies.filter {
//            $0.code.lowercased().contains(search.lowercased()) ||
//            $0.name.lowercased().contains(search.lowercased())
//        }
//    }
//
//    var body: some View {
//        let theme = themeManager.current
//        NavigationStack {
//            ZStack {
//                theme.backgroundPrimary.ignoresSafeArea()
//
//                VStack(spacing: 0) {
//                    // Search
//                    HStack(spacing: 10) {
//                        Image(systemName: "magnifyingglass")
//                            .foregroundStyle(theme.textTertiary)
//                        TextField("Search currency...", text: $search)
//                            .foregroundStyle(theme.textPrimary)
//                    }
//                    .padding(12)
//                    .background(
//                        RoundedRectangle(cornerRadius: 12, style: .continuous)
//                            .fill(theme.backgroundCard)
//                    )
//                    .padding(.horizontal, 16)
//                    .padding(.vertical, 12)
//
//                    // List
//                    ScrollView {
//                        VStack(spacing: 2) {
//                            ForEach(filtered, id: \.code) { currency in
//                                Button(action: {
//                                    CurrencyManager.current = currency.code
//                                    dismiss()
//                                }) {
//                                    HStack {
//                                        Text(currency.symbol)
//                                            .font(.title3.weight(.semibold))
//                                            .foregroundStyle(theme.accent)
//                                            .frame(width: 36)
//
//                                        VStack(alignment: .leading, spacing: 2) {
//                                            Text(currency.code)
//                                                .font(.subheadline.weight(.semibold))
//                                                .foregroundStyle(theme.textPrimary)
//                                            Text(currency.name)
//                                                .font(.caption)
//                                                .foregroundStyle(theme.textSecondary)
//                                        }
//
//                                        Spacer()
//
//                                        if CurrencyManager.current == currency.code {
//                                            Image(systemName: "checkmark.circle.fill")
//                                                .foregroundStyle(theme.accent)
//                                        }
//                                    }
//                                    .padding(.horizontal, 16)
//                                    .padding(.vertical, 12)
//                                    .background(
//                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
//                                            .fill(CurrencyManager.current == currency.code
//                                                  ? theme.accentMuted
//                                                  : Color.clear)
//                                    )
//                                }
//                                .buttonStyle(.plain)
//                            }
//                        }
//                        .padding(.horizontal, 8)
//                    }
//                }
//            }
//            .navigationTitle("Primary Currency")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .topBarTrailing) {
//                    Button("Done") { dismiss() }
//                        .foregroundStyle(theme.accent)
//                }
//            }
//        }
//        .preferredColorScheme(.dark)
//        .presentationDetents([.large])
//    }
//}
//
//// MARK: - ShareSheet (UIActivityViewController wrapper)
//struct ShareSheet: UIViewControllerRepresentable {
//    let url: URL
//
//    func makeUIViewController(context: Context) -> UIActivityViewController {
//        UIActivityViewController(activityItems: [url], applicationActivities: nil)
//    }
//    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
//}
//
//// MARK: - Export wrapper (makes URL Identifiable for .sheet(item:))
//struct ExportWrapper: Identifiable {
//    let id = UUID()
//    let url: URL
//}
//
//// MARK: - Preview
//#Preview {
//    SettingsView()
//        .withTheme()
//        .modelContainer(for: Expense.self, inMemory: true)
//}


//
//  SettingsView.swift
//  Expense Tracker
//

//
//  SettingsView.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData
internal import UniformTypeIdentifiers

struct SettingsView: View {

    @Query private var expenses: [Expense]
    @Environment(\.modelContext) private var context
    @Environment(\.themeManager) var themeManager

    @State private var vm = SettingsViewModel()
    @Environment(\.authManager) var authManager
    @State private var showThemePicker  = false
    @State private var showImportPicker  = false
    @State private var showSignOutConfirm = false

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        ZStack {
            theme.backgroundPrimary.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {

                    // Header
                    HStack {
                        Text("Settings")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundStyle(theme.textPrimary)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    // MARK: Appearance
                    settingsSection(title: "Appearance") {
                        // Theme picker row
                        Button(action: { showThemePicker = true }) {
                            SettingsRow(
                                icon: "paintpalette.fill",
                                iconColor: theme.accent,
                                title: "App Theme",
                                trailing: {
                                    HStack(spacing: 6) {
                                        Circle()
                                            .fill(theme.accent)
                                            .frame(width: 12, height: 12)
                                        Text(themeManager.current.rawValue)
                                            .font(.subheadline)
                                            .foregroundStyle(theme.textSecondary)
                                        Image(systemName: "chevron.right")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(theme.textTertiary)
                                    }
                                }
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // MARK: Data Management
                    settingsSection(title: "Data Management") {
                        // Export CSV
                        Button(action: { vm.exportCSV(expenses: expenses) }) {
                            SettingsRow(
                                icon: "arrow.up.doc.fill",
                                iconColor: Color(hex: "2196F3"),
                                title: "Export CSV",
                                subtitle: "Share your expenses as a CSV file",
                                trailing: {
                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(theme.textTertiary)
                                }
                            )
                        }
                        .buttonStyle(.plain)

                        Divider()
                            .background(theme.border)
                            .padding(.leading, 58)

                        // Import CSV
                        Button(action: { showImportPicker = true }) {
                            SettingsRow(
                                icon: "arrow.down.doc.fill",
                                iconColor: Color(hex: "4CAF50"),
                                title: "Import CSV",
                                subtitle: "Import from a SpendWise CSV file",
                                trailing: {
                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(theme.textTertiary)
                                }
                            )
                        }
                        .buttonStyle(.plain)

                        Divider()
                            .background(theme.border)
                            .padding(.leading, 58)

                        // iCloud Sync (toggle — note: requires CloudKit entitlement to actually function)
                        SettingsRow(
                            icon: "icloud.fill",
                            iconColor: Color(hex: "0EA5E9"),
                            title: "iCloud Sync",
                            subtitle: "Requires iCloud sign-in",
                            trailing: {
                                Toggle("", isOn: $vm.iCloudSyncEnabled)
                                    .tint(theme.accent)
                                    .labelsHidden()
                            }
                        )
                    }

                    // MARK: Preferences
                    settingsSection(title: "Preferences") {
                        // Primary Currency
                        Button(action: { vm.showCurrencyPicker = true }) {
                            SettingsRow(
                                icon: "dollarsign.circle.fill",
                                iconColor: Color(hex: "4CAF50"),
                                title: "Primary Currency",
                                trailing: {
                                    HStack(spacing: 6) {
                                        Text(CurrencyManager.current)
                                            .font(.subheadline)
                                            .foregroundStyle(theme.textSecondary)
                                        Image(systemName: "chevron.right")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(theme.textTertiary)
                                    }
                                }
                            )
                        }
                        .buttonStyle(.plain)

                        Divider()
                            .background(theme.border)
                            .padding(.leading, 58)

                        // Daily Reminders
                        SettingsRow(
                            icon: "bell.fill",
                            iconColor: Color(hex: "FF9800"),
                            title: "Daily Reminders",
                            subtitle: "Remind me to log expenses",
                            trailing: {
                                Toggle("", isOn: $vm.dailyReminderEnabled)
                                    .tint(theme.accent)
                                    .labelsHidden()
                            }
                        )

                        Divider()
                            .background(theme.border)
                            .padding(.leading, 58)

                        // Biometric Security
                        SettingsRow(
                            icon: "faceid",
                            iconColor: Color(hex: "9B59B6"),
                            title: "Biometric Security",
                            subtitle: "Lock app with Face ID / Touch ID",
                            trailing: {
                                Toggle("", isOn: $vm.biometricEnabled)
                                    .tint(theme.accent)
                                    .labelsHidden()
                            }
                        )
                    }

                    // MARK: Danger Zone
                    settingsSection(title: "Danger Zone") {
                        Button(action: { vm.showClearDataConfirm = true }) {
                            SettingsRow(
                                icon: "trash.fill",
                                iconColor: Color(hex: "FF5252"),
                                title: "Clear All Data",
                                subtitle: "Permanently delete all expenses",
                                trailing: {
                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(theme.textTertiary)
                                }
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // MARK: Account
                    settingsSection(title: "Account") {
                        Button(action: { showSignOutConfirm = true }) {
                            SettingsRow(
                                icon: "rectangle.portrait.and.arrow.right",
                                iconColor: Color(hex: "FF5252"),
                                title: authManager.currentUser?.isGuest == true ? "Exit Guest Mode" : "Sign Out",
                                subtitle: authManager.currentUser?.email,
                                trailing: {
                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(theme.textTertiary)
                                }
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // MARK: About SpendWise
                    settingsSection(title: "About SpendWise") {
                        // Rate App
                        Button(action: rateApp) {
                            SettingsRow(
                                icon: "star.fill",
                                iconColor: Color(hex: "F0C040"),
                                title: "Rate App",
                                trailing: {
                                    Image(systemName: "arrow.up.right.square")
                                        .font(.system(size: 14))
                                        .foregroundStyle(theme.textTertiary)
                                }
                            )
                        }
                        .buttonStyle(.plain)

                        Divider()
                            .background(theme.border)
                            .padding(.leading, 58)

                        // Help & Support
                        Button(action: { }) {
                            SettingsRow(
                                icon: "questionmark.circle.fill",
                                iconColor: Color(hex: "607D8B"),
                                title: "Help & Support",
                                trailing: {
                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(theme.textTertiary)
                                }
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // MARK: Version + Legal
                    VStack(spacing: 6) {
                        Text(vm.appVersion)
                            .font(.caption)
                            .foregroundStyle(theme.textTertiary)

                        HStack(spacing: 16) {
                            Button("Privacy Policy") { }
                                .font(.caption)
                                .foregroundStyle(theme.textTertiary)
                            Text("·")
                                .foregroundStyle(theme.textTertiary)
                            Button("Terms of Service") { }
                                .font(.caption)
                                .foregroundStyle(theme.textTertiary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)

                    Spacer().frame(height: 20)
                }
            }
        }
        .navigationBarHidden(true)

        // MARK: - Sheets & Modals
        .sheet(isPresented: $showThemePicker) {
            ThemePickerSheet()
        }
        .sheet(isPresented: $vm.showCurrencyPicker) {
            CurrencyPickerSheet()
        }
        .fileImporter(
            isPresented: $showImportPicker,
            allowedContentTypes: [.commaSeparatedText],
            allowsMultipleSelection: false
        ) { result in
            if let url = try? result.get().first {
                vm.importCSV(url: url, context: context)
            }
        }
        .sheet(item: $vm.exportedFile) { wrapper in
            ShareSheet(url: wrapper.url)
                .presentationDetents([.medium, .large])
        }
        .confirmationDialog(
            "Clear All Data?",
            isPresented: $vm.showClearDataConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete Everything", role: .destructive) {
                vm.clearAllData(context: context)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete all your expenses. This cannot be undone.")
        }
        .confirmationDialog(
            authManager.currentUser?.isGuest == true ? "Exit Guest Mode?" : "Sign Out?",
            isPresented: $showSignOutConfirm,
            titleVisibility: .visible
        ) {
            Button(authManager.currentUser?.isGuest == true ? "Exit Guest Mode" : "Sign Out",
                   role: .destructive) {
                authManager.signOut()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(authManager.currentUser?.isGuest == true
                 ? "You will lose any unsaved guest data."
                 : "You will be returned to the login screen.")
        }
        .overlay {
            if vm.showImportSuccess {
                toastView(
                    message: "Imported \(vm.importedCount) expense\(vm.importedCount == 1 ? "" : "s") ✅",
                    icon: "arrow.down.doc.fill",
                    color: theme.positive
                )
            }
            if vm.showImportError {
                toastView(message: "Import failed. Check file format.", icon: "xmark.circle.fill", color: theme.negative)
            }
            if vm.showExportSuccess {
                toastView(message: "CSV ready to share!", icon: "checkmark.circle.fill", color: theme.positive)
            }
            if vm.showExportError {
                toastView(message: "Export failed. Try again.", icon: "xmark.circle.fill", color: theme.negative)
            }
        }
    }

    // MARK: - Section Builder
    private func settingsSection<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.textTertiary)
                .kerning(1.0)
                .padding(.horizontal, 16)

            VStack(spacing: 0) {
                content()
            }
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.backgroundCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(theme.border, lineWidth: 1)
                    )
            )
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Toast
    private func toastView(message: String, icon: String, color: Color) -> some View {
        VStack {
            Spacer()
            HStack(spacing: 10) {
                Image(systemName: icon).foregroundStyle(color)
                Text(message)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.textPrimary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(
                Capsule()
                    .fill(theme.backgroundCard)
                    .shadow(color: .black.opacity(0.25), radius: 12, y: 4)
            )
            .padding(.bottom, 100)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    withAnimation {
                        vm.showExportSuccess = false
                        vm.showExportError   = false
                    }
                }
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: vm.showExportSuccess)
    }

    private func rateApp() {
        if let url = URL(string: "itms-apps://itunes.apple.com/app/idYOUR_APP_ID?action=write-review") {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - SettingsRow
struct SettingsRow<Trailing: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    var subtitle: String? = nil
    @ViewBuilder let trailing: () -> Trailing

    @Environment(\.themeManager) var themeManager

    var body: some View {
        let theme = themeManager.current
        HStack(spacing: 14) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundStyle(iconColor)
            }

            // Title + subtitle
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(theme.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(theme.textTertiary)
                }
            }

            Spacer()

            trailing()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Theme Picker Sheet
struct ThemePickerSheet: View {
    @Environment(\.themeManager) var themeManager
    @Environment(\.dismiss) var dismiss

    var body: some View {
        let theme = themeManager.current
        NavigationStack {
            ZStack {
                theme.backgroundPrimary.ignoresSafeArea()

                VStack(spacing: 16) {
                    ForEach(AppTheme.allCases) { t in
                        Button(action: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                                themeManager.current = t
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { dismiss() }
                        }) {
                            HStack(spacing: 16) {
                                // App icon preview
                                Image(uiImage: UIImage(named: iconName(for: t)) ?? UIImage())
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 56, height: 56)
                                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                                            .strokeBorder(
                                                themeManager.current == t ? t.accent : Color.clear,
                                                lineWidth: 2.5
                                            )
                                    )

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(t.rawValue)
                                        .font(.headline)
                                        .foregroundStyle(theme.textPrimary)
                                    Text(themeAccentHex(t))
                                        .font(.caption)
                                        .foregroundStyle(theme.textSecondary)
                                }

                                Spacer()

                                if themeManager.current == t {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 22))
                                        .foregroundStyle(t.accent)
                                }
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(theme.backgroundCard)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .strokeBorder(
                                                themeManager.current == t ? t.accent.opacity(0.5) : theme.border,
                                                lineWidth: 1
                                            )
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    Spacer()
                }
                .padding(16)
            }
            .navigationTitle("Choose Theme")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(theme.accent)
                }
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
    }

    private func themeAccentHex(_ t: AppTheme) -> String {
        switch t {
        case .emerald:  return "Emerald green · Default icon"
        case .gold:     return "Warm gold · Ruby icon"
        case .ocean:    return "Ocean blue · Sapphire icon"
        case .midnight: return "Midnight purple · Amethyst icon"
        }
    }

    private func iconName(for t: AppTheme) -> String {
        switch t {
        case .emerald:  return "AppIcon"
        case .gold:     return "AppIcon-Ruby"
        case .ocean:    return "AppIcon-Sapphire"
        case .midnight: return "AppIcon-Amethyst"
        }
    }
}

// MARK: - Currency Picker Sheet
struct CurrencyPickerSheet: View {
    @Environment(\.themeManager) var themeManager
    @Environment(\.dismiss) var dismiss
    @State private var search = ""

    private let currencies: [(code: String, name: String, symbol: String)] = [
        ("USD", "US Dollar", "$"),
        ("EUR", "Euro", "€"),
        ("GBP", "British Pound", "£"),
        ("NGN", "Nigerian Naira", "₦"),
        ("JPY", "Japanese Yen", "¥"),
        ("CAD", "Canadian Dollar", "CA$"),
        ("AUD", "Australian Dollar", "A$"),
        ("CHF", "Swiss Franc", "Fr"),
        ("CNY", "Chinese Yuan", "¥"),
        ("INR", "Indian Rupee", "₹"),
        ("BRL", "Brazilian Real", "R$"),
        ("MXN", "Mexican Peso", "MX$"),
        ("ZAR", "South African Rand", "R"),
        ("AED", "UAE Dirham", "د.إ"),
        ("KES", "Kenyan Shilling", "KSh"),
        ("GHS", "Ghanaian Cedi", "₵"),
    ]

    private var filtered: [(code: String, name: String, symbol: String)] {
        guard !search.isEmpty else { return currencies }
        return currencies.filter {
            $0.code.lowercased().contains(search.lowercased()) ||
            $0.name.lowercased().contains(search.lowercased())
        }
    }

    var body: some View {
        let theme = themeManager.current
        NavigationStack {
            ZStack {
                theme.backgroundPrimary.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Search
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(theme.textTertiary)
                        TextField("Search currency...", text: $search)
                            .foregroundStyle(theme.textPrimary)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(theme.backgroundCard)
                    )
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)

                    // List
                    ScrollView {
                        VStack(spacing: 2) {
                            ForEach(filtered, id: \.code) { currency in
                                Button(action: {
                                    CurrencyManager.current = currency.code
                                    dismiss()
                                }) {
                                    HStack {
                                        Text(currency.symbol)
                                            .font(.title3.weight(.semibold))
                                            .foregroundStyle(theme.accent)
                                            .frame(width: 36)

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(currency.code)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(theme.textPrimary)
                                            Text(currency.name)
                                                .font(.caption)
                                                .foregroundStyle(theme.textSecondary)
                                        }

                                        Spacer()

                                        if CurrencyManager.current == currency.code {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundStyle(theme.accent)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(CurrencyManager.current == currency.code
                                                  ? theme.accentMuted
                                                  : Color.clear)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 8)
                    }
                }
            }
            .navigationTitle("Primary Currency")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(theme.accent)
                }
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.large])
    }
}

// MARK: - ShareSheet (UIActivityViewController wrapper)
struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}

// MARK: - Export wrapper (makes URL Identifiable for .sheet(item:))
struct ExportWrapper: Identifiable {
    let id = UUID()
    let url: URL
}

// MARK: - Preview
#Preview {
    SettingsView()
        .withTheme()
        .modelContainer(for: Expense.self, inMemory: true)
}
