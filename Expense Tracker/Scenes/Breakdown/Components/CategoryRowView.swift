//
//  CategoryRowView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 23/03/2026.
//

import SwiftUI

struct CategoryRowView: View {
    let item: CategoryBreakdown
    let isSelected: Bool
    let theme: AppTheme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {

                ZStack {
                    Circle()
                        .fill(item.category.color.opacity(0.15))
                        .frame(width: 42, height: 42)

                    Image(systemName: item.category.icon)
                        .font(.system(size: 17))
                        .foregroundStyle(item.category.color)
                }

                VStack(alignment: .leading, spacing: 6) {

                    HStack {
                        Text(item.category.rawValue)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(theme.textPrimary)

                        Spacer()

                        Text(item.total.toCurrency())
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(theme.textPrimary)
                    }

                    CategoryProgressBar(
                        percentage: item.percentage,
                        color: item.category.color,
                        theme: theme
                    )

                    HStack {
//                        Text("\(item.count) transaction\(item.count == 1 ? "" : "s")")
//                            .font(.caption)
//                            .foregroundStyle(theme.textTertiary)

                        Spacer()

                        Text(item.percentage.toPercent(decimals: 1))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(item.category.color)
                    }
                }
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(
                isSelected
                ? item.category.color.opacity(0.07)
                : Color.clear
            )
        }
        .buttonStyle(.plain)
    }
}
