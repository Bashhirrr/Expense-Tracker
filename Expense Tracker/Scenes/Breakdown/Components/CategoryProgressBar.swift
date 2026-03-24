//
//  CategoryProgressBar.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 23/03/2026.
//

import SwiftUI

struct CategoryProgressBar: View {
    let percentage: Double
    let color: Color
    let theme: AppTheme

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(theme.backgroundSecondary)

                RoundedRectangle(cornerRadius: 3)
                    .fill(color)
                    .frame(width: geo.size.width * (percentage / 100))
                    .animation(.spring(response: 0.5, dampingFraction: 0.75), value: percentage)
            }
        }
        .frame(height: 5)
    }
}
