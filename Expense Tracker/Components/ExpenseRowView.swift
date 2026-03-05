//
//  ExpenseRowView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  ExpenseRowView.swift
//  Expense Tracker
//
//  Single source of truth for the expense row cell.
//  Used on both the Dashboard (Recent Spendings) and the Expenses list.
//

import SwiftUI

struct ExpenseRowView: View {

    let expense: Expense

    @Environment(\.themeManager) var themeManager
    private var theme: AppTheme { themeManager.current }

    var body: some View {
        HStack(spacing: 14) {

            // MARK: Category Icon
            ZStack {
                Circle()
                    .fill(expense.category.color.opacity(0.15))
                    .frame(width: 46, height: 46)
                Image(systemName: expense.category.icon)
                    .font(.system(size: 19))
                    .foregroundStyle(expense.category.color)
            }

            // MARK: Title + Subtitle
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Text(expense.date.shortTime)
                    Text("·")
                    Text(expense.category.rawValue)
                }
                .font(.caption)
                .foregroundStyle(theme.textSecondary)
            }

            Spacer()

            // MARK: Amount
            Text("-\(expense.displayAmount)")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(theme.negative)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(theme.border, lineWidth: 1)
                )
        )
    }
}
