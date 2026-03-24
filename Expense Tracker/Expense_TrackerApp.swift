//
//  Expense_TrackerApp.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 18/02/2026.
//


//import SwiftUI
//import SwiftData
//
//@main
//struct Expense_TrackerApp: App {
//
//    @State private var authManager = AuthManager.shared
//
//    var sharedModelContainer: ModelContainer = {
//        let schema = Schema([Expense.self])
//        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
//        do {
//            return try ModelContainer(for: schema, configurations: [config])
//        } catch {
//            fatalError("Could not create ModelContainer: \(error)")
//        }
//    }()
//
//    var body: some Scene {
//        WindowGroup {
//            AppRootView()
//                .withTheme()
//                .environment(\.authManager, authManager)
//        }
//        .modelContainer(sharedModelContainer)
//    }
//}
//
//// MARK: - AppRootView
//// Controls the splash → login → main app flow
//struct AppRootView: View {
//
//    @Environment(\.authManager) var authManager
//    @Environment(\.themeManager) var themeManager
//
//    enum AppState { case splash, auth, main }
//    @State private var appState: AppState = .splash
//    @State private var splashToAuthOpacity: Double = 1
//
//    var body: some View {
//        ZStack {
//            switch appState {
//            case .splash:
//                SplashView {
//                    // After splash, decide where to go
//                    withAnimation(.easeInOut(duration: 0.5)) {
//                        splashToAuthOpacity = 0
//                    }
//                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
//                        appState = authManager.isAuthenticated ? .main : .auth
//                        splashToAuthOpacity = 1
//                    }
//                }
//                .opacity(splashToAuthOpacity)
//                .transition(.opacity)
//
//            case .auth:
//                LoginView()
//                    .transition(.asymmetric(
//                        insertion: .move(edge: .bottom).combined(with: .opacity),
//                        removal:   .opacity
//                    ))
//                    .onChange(of: authManager.isAuthenticated) { _, isAuth in
//                        if isAuth {
//                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
//                                appState = .main
//                            }
//                        }
//                    }
//
//            case .main:
//                RootTabView()
//                    .transition(.asymmetric(
//                        insertion: .move(edge: .bottom).combined(with: .opacity),
//                        removal:   .opacity
//                    ))
//                    .onChange(of: authManager.isAuthenticated) { _, isAuth in
//                        if !isAuth {
//                            withAnimation(.easeInOut(duration: 0.4)) {
//                                appState = .auth
//                            }
//                        }
//                    }
//            }
//        }
//        .animation(.easeInOut(duration: 0.4), value: appState)
//        .preferredColorScheme(.dark)
//    }
//}


//
//  Expense_TrackerApp.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData

@main
struct Expense_TrackerApp: App {

    @State private var authManager = AuthManager.shared

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([Expense.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .withTheme()
                .environment(\.authManager, authManager)
                .environment(\.notificationManager, AppNotificationManager.shared)
        }
        .modelContainer(sharedModelContainer)
    }
}

// MARK: - AppRootView
// Controls the splash → login → main app flow
struct AppRootView: View {

    @Environment(\.authManager) var authManager
    @Environment(\.themeManager) var themeManager

    enum AppState { case splash, auth, main }
    @State private var appState: AppState = .splash
    @State private var splashToAuthOpacity: Double = 1

    var body: some View {
        ZStack {
            switch appState {
            case .splash:
                SplashView {
                    // After splash, decide where to go
                    withAnimation(.easeInOut(duration: 0.5)) {
                        splashToAuthOpacity = 0
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        appState = authManager.isAuthenticated ? .main : .auth
                        splashToAuthOpacity = 1
                    }
                }
                .opacity(splashToAuthOpacity)
                .transition(.opacity)

            case .auth:
                LoginView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal:   .opacity
                    ))
                    .onChange(of: authManager.isAuthenticated) { _, isAuth in
                        if isAuth {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                appState = .main
                            }
                        }
                    }

            case .main:
                RootTabView()
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal:   .opacity
                    ))
                    .onChange(of: authManager.isAuthenticated) { _, isAuth in
                        if !isAuth {
                            withAnimation(.easeInOut(duration: 0.4)) {
                                appState = .auth
                            }
                        }
                    }
            }
        }
        .animation(.easeInOut(duration: 0.4), value: appState)
        .preferredColorScheme(.dark)
    }
}
