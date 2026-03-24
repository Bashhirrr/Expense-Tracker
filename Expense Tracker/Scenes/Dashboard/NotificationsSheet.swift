//
//  NotificationsSheet.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 24/03/2026.
//

//
//  NotificationsSheet.swift
//  Expense Tracker
//

import SwiftUI

struct NotificationsSheet: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.themeManager) var themeManager
    @Environment(\.notificationManager) var notifManager

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        NavigationStack {
            ZStack {
                theme.backgroundPrimary.ignoresSafeArea()

                if notifManager.notifications.isEmpty {
                    emptyState
                } else {
                    notificationList
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(theme.textSecondary)
                }
                if !notifManager.notifications.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Mark All Read") {
                            withAnimation { notifManager.markAllRead() }
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(theme.accent)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Notification List
    private var notificationList: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 10) {
                ForEach(notifManager.notifications) { notif in
                    notificationRow(notif)
                        .onTapGesture {
                            withAnimation { notifManager.markRead(notif.id) }
                        }
                }
            }
            .padding(16)
        }
    }

    // MARK: - Row
    private func notificationRow(_ notif: AppNotification) -> some View {
        HStack(alignment: .top, spacing: 14) {
            // Icon
            ZStack {
                Circle()
                    .fill(iconColor(notif.type).opacity(0.15))
                    .frame(width: 42, height: 42)
                Image(systemName: iconName(notif.type))
                    .font(.system(size: 17))
                    .foregroundStyle(iconColor(notif.type))
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(notif.title)
                        .font(.subheadline.weight(notif.isRead ? .medium : .bold))
                        .foregroundStyle(theme.textPrimary)
                    Spacer()
                    if !notif.isRead {
                        Circle()
                            .fill(theme.accent)
                            .frame(width: 8, height: 8)
                    }
                }
                Text(notif.body)
                    .font(.caption)
                    .foregroundStyle(theme.textSecondary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)

                Text(notif.date.relativeFormatted)
                    .font(.caption2)
                    .foregroundStyle(theme.textTertiary)
                    .padding(.top, 2)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(notif.isRead ? theme.backgroundCard : theme.accent.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            notif.isRead ? theme.border : theme.accent.opacity(0.2),
                            lineWidth: 1
                        )
                )
        )
    }

    // MARK: - Empty state
    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "bell.slash.fill")
                .font(.system(size: 40))
                .foregroundStyle(theme.textTertiary)
            VStack(spacing: 6) {
                Text("No notifications")
                    .font(.headline)
                    .foregroundStyle(theme.textPrimary)
                Text("Notifications will appear here\nas you use the app.")
                    .font(.subheadline)
                    .foregroundStyle(theme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            Spacer()
        }
    }

    // MARK: - Helpers
    private func iconName(_ type: NotificationType) -> String {
        switch type {
        case .weeklySummary:  return "chart.bar.fill"
        case .spendingAlert:  return "exclamationmark.triangle.fill"
        case .streakReminder: return "flame.fill"
        case .milestone:      return "star.fill"
        }
    }

    private func iconColor(_ type: NotificationType) -> Color {
        switch type {
        case .weeklySummary:  return Color(hex: "0EA5E9")
        case .spendingAlert:  return Color(hex: "FF9800")
        case .streakReminder: return Color(hex: "FF5252")
        case .milestone:      return Color(hex: "F0C040")
        }
    }
}

// MARK: - Date extension
extension Date {
    var relativeFormatted: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: self, relativeTo: .now)
    }
}
