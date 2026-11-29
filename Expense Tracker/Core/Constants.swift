//
//  Constants.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

import Foundation

enum AppLinks {
    // ⚠️ Replace these before submitting to the App Store.
    // Apple requires a publicly reachable Privacy Policy URL (also entered in App Store Connect).
    static let privacyPolicy  = URL(string: "https://example.com/spendwise/privacy")!
    static let termsOfService = URL(string: "https://example.com/spendwise/terms")!
    static let supportEmail   = "support@example.com"

    static var supportMailURL: URL? {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let subject = "SpendWise Support (v\(version))"
            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(supportEmail)?subject=\(subject)")
    }
}

enum AppConstants {
    /// Must match the iCloud container in "Signing & Capabilities" → iCloud.
    static let cloudKitContainerID = "iCloud.com.bashiru.Expense-Tracker"
}
