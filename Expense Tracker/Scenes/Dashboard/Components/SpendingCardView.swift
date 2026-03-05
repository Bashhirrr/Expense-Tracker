//
//  SpendingCardView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//
//  SpendingCardView.swift
//  Expense Tracker
//

import SwiftUI

struct SpendingCardView: View {

    let total: Double
    let change: Double              // percentage e.g. 12.0 or -5.3
    let onAddExpense: () -> Void
    let onBreakdown: () -> Void

    @Environment(\.themeManager) var themeManager

    private var theme: AppTheme { themeManager.current }

    private var isIncrease: Bool { change >= 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {

            // MARK: Top row
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Spent this month")
                        .font(.subheadline)
                        .foregroundStyle(theme.textSecondary)

                    HStack(alignment: .lastTextBaseline, spacing: 2) {
                        // Split dollars and cents for visual hierarchy
                        let parts = total.toCurrency().components(separatedBy: ".")
                        Text(parts.first ?? "$0")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(theme.textPrimary)
                        if parts.count > 1 {
                            Text(".\(parts[1])")
                                .font(.system(size: 20, weight: .semibold, design: .rounded))
                                .foregroundStyle(theme.textSecondary)
                        }
                    }
                }

                Spacer()

                // Change badge
                HStack(spacing: 4) {
                    Image(systemName: isIncrease ? "arrow.up.right" : "arrow.down.right")
                        .font(.caption2.weight(.bold))
                    Text(abs(change).toPercent(decimals: 1))
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(isIncrease ? theme.negative : theme.positive)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(isIncrease ? theme.negative.opacity(0.15) : theme.positive.opacity(0.15))
                )
            }

            // MARK: Buttons
            HStack(spacing: 12) {
                Button(action: onAddExpense) {
                    Label("Add Expense", systemImage: "plus")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(theme.accent)
                        )
                }

                Button(action: onBreakdown) {
                    Label("Breakdown", systemImage: "chart.pie.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(theme.textPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(theme.backgroundSecondary)
                        )
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(theme.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(theme.border, lineWidth: 1)
                )
        )
    }
}
