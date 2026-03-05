//
//  AppCoordinator.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 18/02/2026.
//

//
//  AppCoordinator.swift
//  Expense Tracker
//

import SwiftUI

@Observable
final class AppCoordinator {

    // MARK: - Navigation Stack
    var path = NavigationPath()

    // MARK: - Modal State
    var activeSheet: SheetRoute?
    var activeFullScreenCover: FullScreenRoute?

    // MARK: - Selected Tab
    var selectedTab: Int = 0

    // MARK: - Push Navigation
    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeLast(path.count)
    }

    // MARK: - Sheets
    func presentSheet(_ route: SheetRoute) {
        activeSheet = route
    }

    func dismissSheet() {
        activeSheet = nil
    }

    // MARK: - Full Screen
    func presentFullScreen(_ route: FullScreenRoute) {
        activeFullScreenCover = route
    }

    func dismissFullScreen() {
        activeFullScreenCover = nil
    }

    // MARK: - Tab switching
    func switchTab(_ index: Int) {
        selectedTab = index
        popToRoot()
    }
}

// MARK: - Preview helper
extension AppCoordinator {
    static var preview: AppCoordinator { AppCoordinator() }
}
