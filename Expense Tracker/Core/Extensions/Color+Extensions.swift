//
//  Color+Extensions.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

import SwiftUI

extension Color {
    /// Initialise from a 6-character hex string (with or without #)
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: .init(charactersIn: "#"))
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8)  & 0xFF) / 255
        let b = Double( int        & 0xFF) / 255

        self.init(red: r, green: g, blue: b)
    }
}
