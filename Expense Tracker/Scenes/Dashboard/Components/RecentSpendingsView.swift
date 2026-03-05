//
//  RecentSpendingsView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  RecentSpendingsView.swift
//  Expense Tracker
//

//
//  RecentSpendingsView.swift
//  Expense Tracker
//

import SwiftUI

struct RecentSpendingsView: View {

    let expenses: [Expense]
    let onSeeAll: () -> Void
    let onTap: (Expense) -> Void

    @Environment(\.themeManager) var themeManager
    private var theme: AppTheme { themeManager.current }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            // MARK: Header
            HStack {
                Text("Recent Spendings")
                    .font(.headline)
                    .foregroundStyle(theme.textPrimary)

                Spacer()

                Button(action: onSeeAll) {
                    Text("See All")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(theme.accent)
                }
            }

            if expenses.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "tray")
                        .font(.system(size: 28))
                        .foregroundStyle(theme.textTertiary)
                    Text("No spendings yet")
                        .font(.subheadline)
                        .foregroundStyle(theme.textTertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                // Use shared ExpenseRowView with consistent 10pt gaps
                VStack(spacing: 10) {
                    ForEach(expenses) { expense in
                        ExpenseRowView(expense: expense)
                            .onTapGesture { onTap(expense) }
                    }
                }
            }
        }
    }
}
