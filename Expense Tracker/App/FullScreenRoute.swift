//
//  FullScreenRoute.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 18/02/2026.
//

//
//  FullScreenRoute.swift
//  Expense Tracker
//

import Foundation

enum FullScreenRoute: Identifiable {
    case clearAllData
    case onboarding   // future use

    var id: String {
        switch self {
        case .clearAllData: return "clearAllData"
        case .onboarding:   return "onboarding"
        }
    }
}
