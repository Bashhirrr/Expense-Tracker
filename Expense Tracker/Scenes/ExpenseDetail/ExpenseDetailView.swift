//
//  ExpenseDetailView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  ExpenseDetailView.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData

struct ExpenseDetailView: View {

    // MARK: - Data
    let expenseID: UUID

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themeManager) var themeManager
    @Environment(AppCoordinator.self) var coordinator

    @Query private var allExpenses: [Expense]

    private var expense: Expense? {
        allExpenses.first { $0.id == expenseID }
    }

    // MARK: - Local state
    @State private var showEditSheet = false
    @State private var showReceiptFullScreen = false
    @State private var showDeleteConfirm = false
    @State private var showReportSheet = false
    @State private var showExportSuccess = false

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        NavigationStack {
            if let expense {
                ZStack(alignment: .bottom) {
                    theme.backgroundPrimary.ignoresSafeArea()

                    // MARK: Scrollable content
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 20) {

                            // Hero section
                            heroSection(expense)

                            // Info grid
                            infoGrid(expense)

                            // Notes
                            if !expense.notes.isEmpty {
                                notesSection(expense)
                            }

                            // Receipt
                            if expense.receiptImageData != nil {
                                receiptSection(expense)
                            }

                            Spacer().frame(height: 100) // space for bottom buttons
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                    }

                    // MARK: Static bottom buttons
                    bottomButtons(expense)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 32)
                        .background(
                            LinearGradient(
                                colors: [theme.backgroundPrimary.opacity(0), theme.backgroundPrimary],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .frame(height: 130)
                            .allowsHitTesting(false),
                            alignment: .bottom
                        )
                }
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Close") { dismiss() }
                            .foregroundStyle(theme.textSecondary)
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button(role: .destructive) {
                                showDeleteConfirm = true
                            } label: {
                                Label("Delete Expense", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .foregroundStyle(theme.textSecondary)
                        }
                    }
                }
                .sheet(isPresented: $showEditSheet) {
                    AddExpenseView(expenseToEdit: expense)
                }
                .fullScreenCover(isPresented: $showReceiptFullScreen) {
                    receiptFullScreenView(expense)
                }
                .sheet(isPresented: $showReportSheet) {
                    reportIssueSheet
                }
                .confirmationDialog("Delete this expense?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                    Button("Delete", role: .destructive) {
                        context.delete(expense)
                        try? context.save()
                        dismiss()
                    }
                    Button("Cancel", role: .cancel) {}
                }
                .overlay {
                    if showExportSuccess {
                        exportSuccessToast
                    }
                }
            } else {
                // Expense not found (deleted)
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 40))
                        .foregroundStyle(theme.textTertiary)
                    Text("Expense not found")
                        .foregroundStyle(theme.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(theme.backgroundPrimary)
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Hero Section
    private func heroSection(_ expense: Expense) -> some View {
        VStack(spacing: 12) {
            // Category icon
            ZStack {
                Circle()
                    .fill(expense.category.color.opacity(0.15))
                    .frame(width: 72, height: 72)
                Image(systemName: expense.category.icon)
                    .font(.system(size: 30))
                    .foregroundStyle(expense.category.color)
            }

            // Title + amount
            VStack(spacing: 6) {
                Text(expense.title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(theme.textPrimary)
                    .multilineTextAlignment(.center)

                Text("-\(expense.displayAmount)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.negative)

                // Status badge
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                    Text("Completed")
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(theme.positive)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(theme.positive.opacity(0.12)))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    // MARK: - Info Grid
    private func infoGrid(_ expense: Expense) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            DetailInfoCell(
                label: "Category",
                value: expense.category.rawValue,
                icon: expense.category.icon,
                iconColor: expense.category.color,
                theme: theme
            )
            DetailInfoCell(
                label: "Method",
                value: expense.paymentMethod.rawValue,
                icon: expense.paymentMethod.icon,
                iconColor: expense.paymentMethod.color,
                theme: theme
            )
            DetailInfoCell(
                label: "Date",
                value: expense.date.addExpenseDisplay,
                icon: "calendar",
                iconColor: theme.accent,
                theme: theme
            )
            DetailInfoCell(
                label: "Time",
                value: expense.date.shortTime,
                icon: "clock.fill",
                iconColor: theme.accent,
                theme: theme
            )
        }
    }

    // MARK: - Notes Section
    private func notesSection(_ expense: Expense) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Notes", systemImage: "text.alignleft")
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.textTertiary)

            Text(expense.notes)
                .font(.subheadline)
                .foregroundStyle(theme.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(theme.border, lineWidth: 1)
                )
        )
    }

    // MARK: - Receipt Section
    private func receiptSection(_ expense: Expense) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Receipt", systemImage: "doc.text.image")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.textTertiary)
                Spacer()
                Button("View Full") {
                    showReceiptFullScreen = true
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.accent)
            }

            if let data = expense.receiptImageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 160)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .onTapGesture { showReceiptFullScreen = true }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(theme.border, lineWidth: 1)
                )
        )
    }

    // MARK: - Bottom Buttons
    private func bottomButtons(_ expense: Expense) -> some View {
        VStack(spacing: 10) {
            // Edit + Export row
            HStack(spacing: 12) {
                Button(action: { showEditSheet = true }) {
                    Label("Edit", systemImage: "pencil")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(theme.accent)
                        )
                }

                Button(action: { exportExpense(expense) }) {
                    Label("Export", systemImage: "square.and.arrow.up")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(theme.textPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(theme.backgroundCard)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(theme.border, lineWidth: 1)
                                )
                        )
                }
            }

            // Report issue
            Button(action: { showReportSheet = true }) {
                Label("Report an Issue", systemImage: "exclamationmark.triangle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.warning)
            }
        }
    }

    // MARK: - Export
    private func exportExpense(_ expense: Expense) {
        let text = """
        SpendWise — Expense Export
        -------------------------
        Title:    \(expense.title)
        Amount:   -\(expense.displayAmount)
        Category: \(expense.category.rawValue)
        Method:   \(expense.paymentMethod.rawValue)
        Date:     \(expense.date.fullDateTime)
        Notes:    \(expense.notes.isEmpty ? "None" : expense.notes)
        """
        let av = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = scene.windows.first?.rootViewController {
            root.present(av, animated: true)
        }
        withAnimation { showExportSuccess = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { showExportSuccess = false }
        }
    }

    // MARK: - Receipt Full Screen
    private func receiptFullScreenView(_ expense: Expense) -> some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let data = expense.receiptImageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            }
            VStack {
                HStack {
                    Spacer()
                    Button(action: { showReceiptFullScreen = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    .padding()
                }
                Spacer()
            }
        }
    }

    // MARK: - Report Issue Sheet
    private var reportIssueSheet: some View {
        NavigationStack {
            ZStack {
                theme.backgroundPrimary.ignoresSafeArea()
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.bubble.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(theme.warning)

                    Text("Report an Issue")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(theme.textPrimary)

                    Text("If there's something wrong with this expense entry, you can flag it here. This helps keep your records accurate.")
                        .font(.subheadline)
                        .foregroundStyle(theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    Button("Got it") { showReportSheet = false }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(theme.warning)
                        )
                        .padding(.horizontal)
                }
                .padding()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { showReportSheet = false }
                        .foregroundStyle(theme.textSecondary)
                }
            }
        }
        .presentationDetents([.medium])
        .preferredColorScheme(.dark)
    }

    // MARK: - Export Toast
    private var exportSuccessToast: some View {
        VStack {
            Spacer()
            HStack(spacing: 10) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(theme.positive)
                Text("Export ready")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.textPrimary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(
                Capsule()
                    .fill(theme.backgroundCard)
                    .shadow(color: .black.opacity(0.3), radius: 12, y: 4)
            )
            .padding(.bottom, 120)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}

// MARK: - Detail Info Cell
private struct DetailInfoCell: View {
    let label: String
    let value: String
    let icon: String
    let iconColor: Color
    let theme: AppTheme

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 34, height: 34)
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundStyle(iconColor)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(theme.textTertiary)
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(theme.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(theme.border, lineWidth: 1)
                )
        )
    }
}

// MARK: - Preview
#Preview {
    ExpenseDetailView(expenseID: UUID())
        .withTheme()
        .environment(AppCoordinator.preview)
        .modelContainer(for: Expense.self, inMemory: true)
}
