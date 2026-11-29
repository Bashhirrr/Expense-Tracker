//
//  SettingsView.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData
import LocalAuthentication
import UniformTypeIdentifiers
import StoreKit

struct SettingsView: View {

    @Query private var expenses: [Expense]
    @Environment(\.modelContext) private var context
    @Environment(\.themeManager) var themeManager
    @Environment(\.appLockManager) var appLockManager
    @Environment(\.authManager) var authManager
    @Environment(DataStore.self) var dataStore
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview

    @State private var vm = SettingsViewModel()
    @State private var showThemePicker = false
    @State private var showImportPicker = false

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        ZStack {
            theme.backgroundPrimary.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    headerView

                    accountSection

                    settingsSection(title: "Appearance") {
                        Button(action: { showThemePicker = true }) {
                            SettingsRow(
                                icon: "paintpalette.fill",
                                iconColor: theme.accent,
                                title: "App Theme",
                                subtitle: "Theme and icon change together",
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

                    settingsSection(title: "Data Management") {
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

                        sectionDivider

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

                        sectionDivider

                        SettingsRow(
                            icon: "icloud.fill",
                            iconColor: Color(hex: "0EA5E9"),
                            title: "iCloud Sync",
                            subtitle: dataStore.syncStatus.subtitle,
                            trailing: {
                                Toggle("", isOn: iCloudSyncBinding)
                                    .tint(theme.accent)
                                    .labelsHidden()
                                    .disabled(dataStore.isSwitching)
                            }
                        )
                    }

                    settingsSection(title: "Preferences") {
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

                        sectionDivider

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

                        sectionDivider

                        SettingsRow(
                            icon: appLockManager.biometryType == .faceID ? "faceid" : "touchid",
                            iconColor: Color(hex: "9B59B6"),
                            title: appLockManager.securityLabel,
                            subtitle: appLockManager.isBiometryAvailable
                                ? "Lock the app when it goes to the background"
                                : "Not available on this device",
                            trailing: {
                                Toggle("", isOn: biometricLockBinding)
                                    .tint(theme.accent)
                                    .labelsHidden()
                                    .disabled(!appLockManager.isBiometryAvailable || appLockManager.isAuthenticating)
                            }
                        )
                    }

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

                    settingsSection(title: "About SpendWise") {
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

                        sectionDivider

                        Button(action: openSupport) {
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

                    footerView

                    Spacer().frame(height: 20)
                }
            }
        }
        .navigationBarHidden(true)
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
            Text(dataStore.isSyncEnabled
                 ? "This will permanently delete all your expenses on every device signed in to your iCloud. This cannot be undone."
                 : "This will permanently delete all your expenses. This cannot be undone.")
        }
        .confirmationDialog(
            authManager.currentUser?.isGuest == true ? "Leave guest mode?" : "Sign out?",
            isPresented: $vm.showSignOutConfirm,
            titleVisibility: .visible
        ) {
            Button(authManager.currentUser?.isGuest == true ? "Continue" : "Sign Out") {
                authManager.signOut()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Your expenses stay on this iPhone.")
        }
        .confirmationDialog(
            "Delete your account?",
            isPresented: $vm.showDeleteAccountConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete Account and Data", role: .destructive) {
                vm.deleteAccount(authManager: authManager, dataStore: dataStore)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes your SpendWise account and permanently deletes all your expenses\(dataStore.isSyncEnabled ? ", including the copies in iCloud" : ""). This cannot be undone.")
        }
        .alert("Biometric Security", isPresented: biometricAlertBinding) {
            Button("OK", role: .cancel) {
                appLockManager.lastErrorMessage = nil
            }
        } message: {
            Text(appLockManager.lastErrorMessage ?? "Unable to use biometric authentication.")
        }
        .overlay {
            if let toast = activeToast {
                toastView(message: toast.message, icon: toast.icon, color: toast.color)
            }
        }
    }

    private var headerView: some View {
        HStack {
            Text("Settings")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(theme.textPrimary)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: - Account

    @ViewBuilder
    private var accountSection: some View {
        if let user = authManager.currentUser {
            settingsSection(title: "Account") {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [theme.accentLight, theme.accent],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        if user.isGuest {
                            Image(systemName: "person.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(.white)
                        } else {
                            Text(user.initials)
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(width: 48, height: 48)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(user.name)
                            .font(.headline)
                            .foregroundStyle(theme.textPrimary)
                        Text(user.email.isEmpty ? user.provider.label : user.email)
                            .font(.caption)
                            .foregroundStyle(theme.textSecondary)
                            .lineLimit(1)
                    }

                    Spacer()

                    if user.provider == .apple {
                        Image(systemName: "apple.logo")
                            .foregroundStyle(theme.textTertiary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)

                sectionDivider

                if user.isGuest {
                    Button(action: { vm.showSignOutConfirm = true }) {
                        SettingsRow(
                            icon: "person.crop.circle.badge.plus",
                            iconColor: theme.accent,
                            title: "Sign In or Create Account",
                            subtitle: "Your expenses will still be here",
                            trailing: {
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(theme.textTertiary)
                            }
                        )
                    }
                    .buttonStyle(.plain)
                } else {
                    Button(action: { vm.showSignOutConfirm = true }) {
                        SettingsRow(
                            icon: "rectangle.portrait.and.arrow.right",
                            iconColor: Color(hex: "607D8B"),
                            title: "Sign Out",
                            trailing: {
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(theme.textTertiary)
                            }
                        )
                    }
                    .buttonStyle(.plain)

                    sectionDivider

                    Button(action: { vm.showDeleteAccountConfirm = true }) {
                        SettingsRow(
                            icon: "person.crop.circle.badge.xmark",
                            iconColor: Color(hex: "FF5252"),
                            title: "Delete Account",
                            subtitle: "Removes your account and all expenses",
                            trailing: {
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(theme.textTertiary)
                            }
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var iCloudSyncBinding: Binding<Bool> {
        Binding(
            get: { dataStore.isSyncEnabled },
            set: { dataStore.setSyncEnabled($0) }
        )
    }

    private func openSupport() {
        if let url = AppLinks.supportMailURL {
            openURL(url)
        }
    }

    private var biometricLockBinding: Binding<Bool> {
        Binding(
            get: { appLockManager.isBiometricLockEnabled },
            set: { newValue in
                Task {
                    if newValue {
                        _ = await appLockManager.enableBiometricLock()
                    } else {
                        appLockManager.disableBiometricLock()
                    }
                }
            }
        )
    }

    private var biometricAlertBinding: Binding<Bool> {
        Binding(
            get: { appLockManager.lastErrorMessage != nil },
            set: { shouldShow in
                if !shouldShow {
                    appLockManager.lastErrorMessage = nil
                }
            }
        )
    }

    private var footerView: some View {
        VStack(spacing: 6) {
            Text(vm.appVersion)
                .font(.caption)
                .foregroundStyle(theme.textTertiary)

            HStack(spacing: 16) {
                Button("Privacy Policy") { openURL(AppLinks.privacyPolicy) }
                    .font(.caption)
                    .foregroundStyle(theme.textTertiary)
                Text("·")
                    .foregroundStyle(theme.textTertiary)
                Button("Terms of Service") { openURL(AppLinks.termsOfService) }
                    .font(.caption)
                    .foregroundStyle(theme.textTertiary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private var sectionDivider: some View {
        Divider()
            .background(theme.border)
            .padding(.leading, 58)
    }

    private var activeToast: (message: String, icon: String, color: Color)? {
        if vm.showImportSuccess {
            return (
                "Imported \(vm.importedCount) expense\(vm.importedCount == 1 ? "" : "s")",
                "arrow.down.doc.fill",
                theme.positive
            )
        }
        if vm.showImportError {
            return ("Import failed. Check file format.", "xmark.circle.fill", theme.negative)
        }
        if vm.showExportSuccess {
            return ("CSV ready to share!", "checkmark.circle.fill", theme.positive)
        }
        if vm.showExportError {
            return ("Export failed. Try again.", "xmark.circle.fill", theme.negative)
        }
        return nil
    }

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

    private func toastView(message: String, icon: String, color: Color) -> some View {
        VStack {
            Spacer()
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundStyle(color)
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
                        vm.showImportSuccess = false
                        vm.showImportError = false
                        vm.showExportSuccess = false
                        vm.showExportError = false
                    }
                }
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: message)
    }

    private func rateApp() {
        requestReview()
    }
}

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
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundStyle(iconColor)
            }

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
        case .emerald:
            return "Emerald green · Default icon"
        case .gold:
            return "Warm gold · Ruby icon"
        case .ocean:
            return "Ocean blue · Sapphire icon"
        case .midnight:
            return "Midnight purple · Amethyst icon"
        }
    }

    private func iconName(for t: AppTheme) -> String {
        switch t {
        case .emerald:
            return "AppIcon"
        case .gold:
            return "AppIcon-Ruby"
        case .ocean:
            return "AppIcon-Sapphire"
        case .midnight:
            return "AppIcon-Amethyst"
        }
    }
}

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
                                            .fill(
                                                CurrencyManager.current == currency.code
                                                ? theme.accentMuted
                                                : Color.clear
                                            )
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

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}

struct ExportWrapper: Identifiable {
    let id = UUID()
    let url: URL
}

#Preview {
    SettingsView()
        .withTheme()
        .environment(DataStore.shared)
        .modelContainer(for: Expense.self, inMemory: true)
}
