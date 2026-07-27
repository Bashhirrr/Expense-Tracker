//
//  AppCoordinator.swift
//  Expense Tracker
//

import SwiftUI

@Observable
final class AppCoordinator {

    var activeSheet: SheetRoute?
    var selectedTab: Int = 0

    func presentSheet(_ route: SheetRoute) {
        activeSheet = route
    }

    func dismissSheet() {
        activeSheet = nil
    }

    func switchTab(_ index: Int) {
        selectedTab = index
    }
}

extension AppCoordinator {
    static var preview: AppCoordinator { AppCoordinator() }
}
