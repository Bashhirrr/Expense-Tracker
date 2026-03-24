//
//  FilterSheetView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 23/03/2026.
//

//
//  FilterSheetView.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData

struct FilterSheetView: View {

    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themeManager) var themeManager

    var onApply: (Date, Date) -> Void
    var onReset: () -> Void

    @State private var startDate: Date
    @State private var endDate: Date
    @State private var expandingStart = false
    @State private var expandingEnd = true

    private var theme: AppTheme { themeManager.current }

    init(
        currentStart: Date? = nil,
        currentEnd: Date? = nil,
        onApply: @escaping (Date, Date) -> Void,
        onReset: @escaping () -> Void
    ) {
        let cal = Calendar.current
        let defaultStart = cal.startOfMonth(for: .now)
        _startDate = State(initialValue: currentStart ?? defaultStart)
        _endDate   = State(initialValue: currentEnd ?? .now)
        self.onApply = onApply
        self.onReset = onReset
    }

    private var resultCount: Int {
        expenses.filter { $0.date >= startDate.startOfDay && $0.date <= endDate.endOfDay }.count
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                theme.backgroundPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {

                        VStack(alignment: .leading, spacing: 12) {
                            Text("CUSTOM RANGE")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(theme.textTertiary)
                                .kerning(1.0)
                                .padding(.horizontal, 16)

                            // Start Date row
                            dateRow(
                                label: "Start Date",
                                icon: "calendar",
                                date: startDate,
                                isExpanded: expandingStart
                            ) {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    expandingStart.toggle()
                                    if expandingStart { expandingEnd = false }
                                }
                            }

                            if expandingStart {
                                scrollPicker(selection: $startDate, max: endDate)
                                    .transition(.opacity.combined(with: .move(edge: .top)))
                            }

                            // End Date row
                            dateRow(
                                label: "End Date",
                                icon: "calendar.badge.checkmark",
                                date: endDate,
                                isExpanded: expandingEnd
                            ) {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    expandingEnd.toggle()
                                    if expandingEnd { expandingStart = false }
                                }
                            }

                            if expandingEnd {
                                scrollPicker(selection: $endDate, min: startDate, max: .now)
                                    .transition(.opacity.combined(with: .move(edge: .top)))
                            }
                        }
                        .padding(.top, 8)

                        Spacer().frame(height: 100)
                    }
                }

                // Sticky apply button
                applyButton
                    .padding(.horizontal, 16)
                    .padding(.bottom, 36)
                    .padding(.top, 12)
                    .background(
                        LinearGradient(
                            colors: [theme.backgroundPrimary.opacity(0), theme.backgroundPrimary],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .ignoresSafeArea()
                    )
            }
            .navigationTitle("Filter by Date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(theme.textSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Reset") { onReset(); dismiss() }
                        .foregroundStyle(theme.accent)
                        .fontWeight(.semibold)
                }
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Date Row Header
    private func dateRow(
        label: String,
        icon: String,
        date: Date,
        isExpanded: Bool,
        onTap: @escaping () -> Void
    ) -> some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(theme.accent.opacity(isExpanded ? 0.25 : 0.12))
                        .frame(width: 38, height: 38)
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundStyle(isExpanded ? theme.accent : theme.textSecondary)
                }

                Text(label)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(isExpanded ? theme.textPrimary : theme.textSecondary)

                Spacer()

                Text(date.formatted(date: .abbreviated, time: .omitted))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.textPrimary)

                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.textTertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.backgroundCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(
                                isExpanded ? theme.accent.opacity(0.4) : theme.border,
                                lineWidth: isExpanded ? 1.5 : 1
                            )
                    )
            )
            .padding(.horizontal, 16)
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.2), value: isExpanded)
    }

    // MARK: - Scroll Wheel Picker
    private func scrollPicker(
        selection: Binding<Date>,
        min: Date? = nil,
        max: Date? = nil
    ) -> some View {
        DatePicker(
            "",
            selection: selection,
            in: (min ?? .distantPast)...(max ?? .distantFuture),
            displayedComponents: .date
        )
        .datePickerStyle(.wheel)
        .labelsHidden()
        .tint(theme.accent)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(theme.accent.opacity(0.25), lineWidth: 1)
                )
        )
        .padding(.horizontal, 16)
    }

    // MARK: - Apply Button
    private var applyButton: some View {
        Button(action: {
            onApply(startDate.startOfDay, endDate.endOfDay)
            dismiss()
        }) {
            HStack(spacing: 12) {
                Text("Apply Filter")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("\(resultCount) Result\(resultCount == 1 ? "" : "s")")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(.white.opacity(0.15)))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(theme.accent)
                    .shadow(color: theme.accent.opacity(0.4), radius: 12, y: 6)
            )
        }
        .disabled(startDate > endDate)
    }
}

// MARK: - Date helpers
extension Date {
    var startOfDay: Date { Calendar.current.startOfDay(for: self) }
    var endOfDay: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)!.addingTimeInterval(-1)
    }
}

#Preview {
    FilterSheetView(onApply: { _, _ in }, onReset: {})
        .withTheme()
        .modelContainer(for: Expense.self, inMemory: true)
}
