//
//  DataStore.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 25/11/2026.
//
//  Owns the SwiftData ModelContainer and switches it between
//  on-device only and iCloud (CloudKit private database) sync.
//
//  Both modes use the same on-disk store file, so turning sync on uploads
//  existing expenses, and turning it off keeps everything on the iPhone.
//

import SwiftUI
import SwiftData

@Observable
final class DataStore {

    enum SyncStatus: Equatable {
        case off
        case on
        case unavailable(String)

        var subtitle: String {
            switch self {
            case .off:                      return "Off — saved on this iPhone only"
            case .on:                       return "On — synced across your devices"
            case .unavailable(let message): return message
            }
        }
    }

    static let shared = DataStore()
    static let syncPreferenceKey = "iCloudSyncEnabled"

    private(set) var container: ModelContainer
    private(set) var syncStatus: SyncStatus
    private(set) var isSwitching = false

    var isSyncEnabled: Bool { syncStatus == .on }

    private init() {
        let wantsSync = UserDefaults.standard.bool(forKey: Self.syncPreferenceKey)
        let result = Self.makeContainer(sync: wantsSync && Self.isICloudSignedIn)
        container  = result.container
        syncStatus = result.status

        if wantsSync && !Self.isICloudSignedIn {
            syncStatus = .unavailable("Sign in to iCloud in the Settings app to sync")
        }
    }

    /// Turns iCloud sync on or off and rebuilds the container.
    func setSyncEnabled(_ enabled: Bool) {
        guard !isSwitching else { return }

        if enabled && !Self.isICloudSignedIn {
            UserDefaults.standard.set(false, forKey: Self.syncPreferenceKey)
            syncStatus = .unavailable("Sign in to iCloud in the Settings app to sync")
            return
        }

        isSwitching = true
        defer { isSwitching = false }

        // Flush pending edits before swapping containers.
        try? container.mainContext.save()

        let result = Self.makeContainer(sync: enabled)
        container  = result.container
        syncStatus = result.status
        UserDefaults.standard.set(result.status == .on, forKey: Self.syncPreferenceKey)
    }

    /// Wipes every expense (used by "Clear All Data" and "Delete Account").
    /// With sync on, this also removes them from iCloud.
    func deleteAllExpenses() {
        let context = container.mainContext
        try? context.delete(model: Expense.self)
        try? context.save()
    }

    // MARK: - Container factory

    private static var isICloudSignedIn: Bool {
        FileManager.default.ubiquityIdentityToken != nil
    }

    private static func makeContainer(sync: Bool) -> (container: ModelContainer, status: SyncStatus) {
        let schema = Schema([Expense.self])

        if sync {
            let cloudConfig = ModelConfiguration(
                schema: schema,
                cloudKitDatabase: .private(AppConstants.cloudKitContainerID)
            )
            if let container = try? ModelContainer(for: schema, configurations: [cloudConfig]) {
                return (container, .on)
            }
        }

        // `.none` is important: the default (.automatic) would start syncing
        // as soon as the app has the iCloud entitlement, even with the toggle off.
        let localConfig = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
        if let container = try? ModelContainer(for: schema, configurations: [localConfig]) {
            return (container, sync ? .unavailable("iCloud sync couldn't start — saved on this iPhone") : .off)
        }

        // Last resort so the app still opens instead of crashing at launch.
        let memoryConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        do {
            let container = try ModelContainer(for: schema, configurations: [memoryConfig])
            return (container, .unavailable("Storage error — changes won't be saved. Restart the app."))
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
}
