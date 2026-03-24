


//
//  ExpensesView.swift
//  Expense Tracker
//

//
//  ExpensesView.swift
//  Expense Tracker
//

//import SwiftUI
//import SwiftData
//
//struct ExpensesView: View {
//
//    // MARK: - Data
//    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
//    @Environment(\.modelContext) private var context
//    @Environment(\.themeManager) var themeManager
//    @Environment(AppCoordinator.self) var coordinator
//
//    // MARK: - State
//    @State private var vm = ExpensesViewModel()
//    @FocusState private var searchFocused: Bool
//
//    private var theme: AppTheme { themeManager.current }
//
//    private var grouped: [(key: String, expenses: [Expense])] {
//        vm.groupedExpenses(from: expenses)
//    }
//
//    var body: some View {
//        ZStack(alignment: .bottomTrailing) {
//            theme.backgroundPrimary.ignoresSafeArea()
//
//            VStack(spacing: 0) {
//
//                // MARK: Header
//                headerView
//                    .padding(.horizontal, 16)
//                    .padding(.top, 8)
//                    .padding(.bottom, 12)
//
//                // MARK: Search Bar
//                searchBar
//                    .padding(.horizontal, 16)
//                    .padding(.bottom, 12)
//
//                // MARK: Quick Filter Pills
//                quickFilterRow
//                    .padding(.bottom, 12)
//
//                // MARK: Content
//                if expenses.isEmpty {
//                    emptyStateView
//                } else if grouped.isEmpty {
//                    noResultsView
//                } else {
//                    expensesList
//                }
//            }
//
//            // MARK: FAB — Add Expense
//            if !expenses.isEmpty {
//                fabButton
//                    .padding(.trailing, 20)
//                    .padding(.bottom, 24)
//            }
//        }
//        .navigationBarHidden(true)
//    }
//
//    // MARK: - Header
//    // Clean — just title on left, filter icon on right
//    private var headerView: some View {
//        HStack {
//            Text("Expenses")
//                .font(.system(size: 26, weight: .bold, design: .rounded))
//                .foregroundStyle(theme.textPrimary)
//
//            Spacer()
//
//            // Filter button — badge when a filter is active
//            Button(action: { coordinator.presentSheet(.filterSheet) }) {
//                ZStack(alignment: .topTrailing) {
//                    Image(systemName: "line.3.horizontal.decrease.circle")
//                        .font(.system(size: 22))
//                        .foregroundStyle(vm.hasActiveFilters ? theme.accent : theme.textSecondary)
//
//                    if vm.hasActiveFilters {
//                        Circle()
//                            .fill(theme.accent)
//                            .frame(width: 8, height: 8)
//                            .offset(x: 2, y: -2)
//                    }
//                }
//            }
//        }
//    }
//
//    // MARK: - Search Bar
//    private var searchBar: some View {
//        HStack(spacing: 10) {
//            Image(systemName: "magnifyingglass")
//                .font(.system(size: 15))
//                .foregroundStyle(theme.textTertiary)
//
//            TextField("Search expenses...", text: $vm.searchText)
//                .font(.subheadline)
//                .foregroundStyle(theme.textPrimary)
//                .focused($searchFocused)
//                .submitLabel(.search)
//                .autocorrectionDisabled()
//
//            if !vm.searchText.isEmpty {
//                Button(action: { withAnimation { vm.searchText = "" } }) {
//                    Image(systemName: "xmark.circle.fill")
//                        .font(.system(size: 15))
//                        .foregroundStyle(theme.textTertiary)
//                }
//            }
//        }
//        .padding(.horizontal, 14)
//        .padding(.vertical, 12)
//        .background(
//            RoundedRectangle(cornerRadius: 14, style: .continuous)
//                .fill(theme.backgroundCard)
//                .overlay(
//                    RoundedRectangle(cornerRadius: 14, style: .continuous)
//                        .strokeBorder(searchFocused ? theme.accent.opacity(0.5) : theme.border, lineWidth: 1)
//                )
//        )
//        .animation(.easeInOut(duration: 0.2), value: searchFocused)
//    }
//
//    // MARK: - Quick Filter Pills
//    private var quickFilterRow: some View {
//        ScrollView(.horizontal, showsIndicators: false) {
//            HStack(spacing: 8) {
//                ForEach(vm.quickFilters) { period in
//                    FilterPill(
//                        title: period.rawValue,
//                        isSelected: vm.selectedPeriod == period,
//                        theme: theme
//                    ) {
//                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
//                            vm.selectedPeriod = period
//                            searchFocused = false
//                        }
//                    }
//                }
//
//                // Active category pill
//                if let cat = vm.selectedCategory {
//                    FilterPill(
//                        title: cat.rawValue,
//                        isSelected: true,
//                        icon: cat.icon,
//                        iconColor: cat.color,
//                        theme: theme,
//                        showRemove: true
//                    ) {
//                        withAnimation { vm.selectedCategory = nil }
//                    }
//                }
//            }
//            .padding(.horizontal, 16)
//        }
//    }
//
//    // MARK: - Expenses List
//    private var expensesList: some View {
//        ScrollView(showsIndicators: false) {
//            LazyVStack(spacing: 24, pinnedViews: .sectionHeaders) {
//                ForEach(grouped, id: \.key) { section in
//                    Section {
//                        // 10pt gap between rows — matches design
//                        VStack(spacing: 10) {
//                            ForEach(section.expenses) { expense in
//                                ExpenseRowView(expense: expense)
//                                    .onTapGesture {
//                                        coordinator.presentSheet(.expenseDetail(id: expense.id))
//                                    }
//                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
//                                        Button(role: .destructive) {
//                                            deleteExpense(expense)
//                                        } label: {
//                                            Label("Delete", systemImage: "trash")
//                                        }
//                                    }
//                                    .swipeActions(edge: .leading) {
//                                        Button {
//                                            coordinator.presentSheet(.editExpense(id: expense.id))
//                                        } label: {
//                                            Label("Edit", systemImage: "pencil")
//                                        }
//                                        .tint(theme.accent)
//                                    }
//                            }
//                        }
//                    } header: {
//                        sectionHeader(
//                            title: section.key,
//                            total: vm.sectionTotal(section.expenses)
//                        )
//                    }
//                }
//
//                // Extra padding so FAB doesn't cover last row
//                Spacer().frame(height: 80)
//            }
//            .padding(.horizontal, 16)
//        }
//        .scrollDismissesKeyboard(.immediately)
//    }
//
//    // MARK: - Section Header
//    private func sectionHeader(title: String, total: String) -> some View {
//        HStack {
//            Text(title)
//                .font(.subheadline.weight(.semibold))
//                .foregroundStyle(theme.textSecondary)
//            Spacer()
//            Text(total)
//                .font(.subheadline.weight(.semibold))
//                .foregroundStyle(theme.negative.opacity(0.8))
//        }
//        .padding(.vertical, 8)
//        .padding(.horizontal, 4)
//        .background(theme.backgroundPrimary)
//    }
//
//    // MARK: - FAB Button
//    private var fabButton: some View {
//        Button(action: { coordinator.presentSheet(.addExpense) }) {
//            Image(systemName: "plus")
//                .font(.system(size: 22, weight: .bold))
//                .foregroundStyle(.white)
//                .frame(width: 56, height: 56)
//                .background(
//                    Circle()
//                        .fill(theme.accent)
//                        .shadow(color: theme.accent.opacity(0.45), radius: 12, x: 0, y: 6)
//                )
//        }
//    }
//
//    // MARK: - Empty State
//    private var emptyStateView: some View {
//        VStack(spacing: 0) {
//            Spacer()
//            VStack(spacing: 20) {
//                ZStack {
//                    Circle()
//                        .fill(theme.accentMuted)
//                        .frame(width: 110, height: 110)
//                    Image(systemName: "receipt")
//                        .font(.system(size: 46))
//                        .foregroundStyle(theme.accent)
//                }
//
//                VStack(spacing: 8) {
//                    Text("No spendings yet")
//                        .font(.title3.weight(.bold))
//                        .foregroundStyle(theme.textPrimary)
//                    Text("Start logging your expenses to see\nthem organised here.")
//                        .font(.subheadline)
//                        .foregroundStyle(theme.textSecondary)
//                        .multilineTextAlignment(.center)
//                        .lineSpacing(4)
//                }
//
//                Button(action: { coordinator.presentSheet(.addExpense) }) {
//                    Label("Add First Expense", systemImage: "plus")
//                        .font(.subheadline.weight(.semibold))
//                        .foregroundStyle(.white)
//                        .padding(.horizontal, 28)
//                        .padding(.vertical, 14)
//                        .background(Capsule().fill(theme.accent))
//                }
//            }
//            Spacer()
//        }
//        .frame(maxWidth: .infinity)
//    }
//
//    // MARK: - No Results
//    private var noResultsView: some View {
//        VStack(spacing: 0) {
//            Spacer()
//            VStack(spacing: 16) {
//                Image(systemName: "magnifyingglass")
//                    .font(.system(size: 40))
//                    .foregroundStyle(theme.textTertiary)
//
//                VStack(spacing: 6) {
//                    Text("No results found")
//                        .font(.headline)
//                        .foregroundStyle(theme.textPrimary)
//                    Text("Try adjusting your search or filters")
//                        .font(.subheadline)
//                        .foregroundStyle(theme.textSecondary)
//                }
//
//                Button(action: { vm.clearFilters() }) {
//                    Text("Clear Filters")
//                        .font(.subheadline.weight(.semibold))
//                        .foregroundStyle(theme.accent)
//                        .padding(.horizontal, 24)
//                        .padding(.vertical, 10)
//                        .background(
//                            Capsule().strokeBorder(theme.accent, lineWidth: 1.5)
//                        )
//                }
//            }
//            Spacer()
//        }
//        .frame(maxWidth: .infinity)
//    }
//
//    // MARK: - Delete
//    private func deleteExpense(_ expense: Expense) {
//        withAnimation {
//            context.delete(expense)
//            try? context.save()
//        }
//    }
//}
//
//// MARK: - Filter Pill
//struct FilterPill: View {
//    let title: String
//    let isSelected: Bool
//    var icon: String? = nil
//    var iconColor: Color? = nil
//    let theme: AppTheme
//    var showRemove: Bool = false
//    let onTap: () -> Void
//
//    var body: some View {
//        Button(action: onTap) {
//            HStack(spacing: 5) {
//                if let icon {
//                    Image(systemName: icon)
//                        .font(.caption.weight(.semibold))
//                        .foregroundStyle(iconColor ?? theme.accent)
//                }
//                Text(title)
//                    .font(.subheadline.weight(.medium))
//                    .lineLimit(1)
//                if showRemove {
//                    Image(systemName: "xmark")
//                        .font(.caption2.weight(.bold))
//                        .opacity(0.7)
//                }
//            }
//            .foregroundStyle(isSelected ? .white : theme.textSecondary)
//            .padding(.horizontal, 14)
//            .padding(.vertical, 8)
//            .background(
//                Capsule()
//                    .fill(isSelected ? theme.accent : theme.backgroundCard)
//                    .overlay(
//                        Capsule().strokeBorder(isSelected ? theme.accent : theme.border, lineWidth: 1)
//                    )
//            )
//        }
//        .buttonStyle(.plain)
//    }
//}
//
//// MARK: - Preview
//#Preview {
//    ExpensesView()
//        .withTheme()
//        .environment(AppCoordinator.preview)
//        .modelContainer(for: Expense.self, inMemory: true)
//}



//
//  ExpensesView.swift
//  Expense Tracker
//

//
//  ExpensesView.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData

struct ExpensesView: View {

    // MARK: - Data
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Environment(\.modelContext) private var context
    @Environment(\.themeManager) var themeManager
    @Environment(AppCoordinator.self) var coordinator

    // MARK: - State
    @State private var vm = ExpensesViewModel()
    @State private var showFilterSheet = false
    @FocusState private var searchFocused: Bool

    private var theme: AppTheme { themeManager.current }

    private var grouped: [(key: String, expenses: [Expense])] {
        vm.groupedExpenses(from: expenses)
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            theme.backgroundPrimary.ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: Header
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 12)

                // MARK: Search Bar
                searchBar
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)

                // MARK: Quick Filter Pills
                quickFilterRow
                    .padding(.bottom, 12)

                // MARK: Content
                if expenses.isEmpty {
                    emptyStateView
                } else if grouped.isEmpty {
                    noResultsView
                } else {
                    expensesList
                }
            }

            // MARK: FAB — Add Expense
            if !expenses.isEmpty {
                fabButton
                    .padding(.trailing, 20)
                    .padding(.bottom, 24)
            }
        }
        .sheet(isPresented: $showFilterSheet) {
            FilterSheetView(
                currentStart: vm.customStartDate,
                currentEnd: vm.customEndDate,
                onApply: { start, end in
                    withAnimation { vm.applyCustomRange(start: start, end: end) }
                },
                onReset: {
                    withAnimation { vm.clearFilters() }
                }
            )
        }
        .navigationBarHidden(true)
    }

    // MARK: - Header
    // Clean — just title on left, filter icon on right
    private var headerView: some View {
        HStack {
            Text("Expenses")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(theme.textPrimary)

            Spacer()

            // Filter button — funnel icon, badge only when filters are active
            Button(action: { showFilterSheet = true }) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "line.3.horizontal.decrease")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(vm.hasActiveFilters ? theme.accent : theme.textSecondary)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(theme.backgroundCard))

                    if vm.hasActiveFilters {
                        ZStack {
                            Circle().fill(theme.backgroundPrimary).frame(width: 13, height: 13)
                            Circle().fill(theme.accent).frame(width: 9, height: 9)
                        }
                        .offset(x: 3, y: -3)
                    }
                }
            }
        }
    }

    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15))
                .foregroundStyle(theme.textTertiary)

            TextField("Search expenses...", text: $vm.searchText)
                .font(.subheadline)
                .foregroundStyle(theme.textPrimary)
                .focused($searchFocused)
                .submitLabel(.search)
                .autocorrectionDisabled()

            if !vm.searchText.isEmpty {
                Button(action: { withAnimation { vm.searchText = "" } }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(theme.textTertiary)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(theme.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(searchFocused ? theme.accent.opacity(0.5) : theme.border, lineWidth: 1)
                )
        )
        .animation(.easeInOut(duration: 0.2), value: searchFocused)
    }

    // MARK: - Quick Filter Pills
    private var quickFilterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(vm.quickFilters) { period in
                    FilterPill(
                        title: period.rawValue,
                        isSelected: vm.selectedPeriod == period,
                        theme: theme
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                            vm.selectedPeriod = period
                            searchFocused = false
                        }
                    }
                }

                // Active category pill
                if let cat = vm.selectedCategory {
                    FilterPill(
                        title: cat.rawValue,
                        isSelected: true,
                        icon: cat.icon,
                        iconColor: cat.color,
                        theme: theme,
                        showRemove: true
                    ) {
                        withAnimation { vm.selectedCategory = nil }
                    }
                }

                // Active custom date range pill
                if let label = vm.customRangeLabel {
                    FilterPill(
                        title: label,
                        isSelected: true,
                        icon: "calendar",
                        iconColor: theme.accent,
                        theme: theme,
                        showRemove: true
                    ) {
                        withAnimation { vm.customStartDate = nil; vm.customEndDate = nil }
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Expenses List
    private var expensesList: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 24, pinnedViews: .sectionHeaders) {
                ForEach(grouped, id: \.key) { section in
                    Section {
                        // 10pt gap between rows — matches design
                        VStack(spacing: 10) {
                            ForEach(section.expenses) { expense in
                                ExpenseRowView(expense: expense)
                                    .onTapGesture {
                                        coordinator.presentSheet(.expenseDetail(id: expense.id))
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            deleteExpense(expense)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                    .swipeActions(edge: .leading) {
                                        Button {
                                            coordinator.presentSheet(.editExpense(id: expense.id))
                                        } label: {
                                            Label("Edit", systemImage: "pencil")
                                        }
                                        .tint(theme.accent)
                                    }
                            }
                        }
                    } header: {
                        sectionHeader(
                            title: section.key,
                            total: vm.sectionTotal(section.expenses)
                        )
                    }
                }

                // Extra padding so FAB doesn't cover last row
                Spacer().frame(height: 80)
            }
            .padding(.horizontal, 16)
        }
        .scrollDismissesKeyboard(.immediately)
    }

    // MARK: - Section Header
    private func sectionHeader(title: String, total: String) -> some View {
        HStack {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.textSecondary)
            Spacer()
            Text(total)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.negative.opacity(0.8))
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .background(theme.backgroundPrimary)
    }

    // MARK: - FAB Button
    private var fabButton: some View {
        Button(action: { coordinator.presentSheet(.addExpense) }) {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(
                    Circle()
                        .fill(theme.accent)
                        .shadow(color: theme.accent.opacity(0.45), radius: 12, x: 0, y: 6)
                )
        }
    }

    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(theme.accentMuted)
                        .frame(width: 110, height: 110)
                    Image(systemName: "receipt")
                        .font(.system(size: 46))
                        .foregroundStyle(theme.accent)
                }

                VStack(spacing: 8) {
                    Text("No spendings yet")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(theme.textPrimary)
                    Text("Start logging your expenses to see\nthem organised here.")
                        .font(.subheadline)
                        .foregroundStyle(theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }

                Button(action: { coordinator.presentSheet(.addExpense) }) {
                    Label("Add First Expense", systemImage: "plus")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(Capsule().fill(theme.accent))
                }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - No Results
    private var noResultsView: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 16) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 40))
                    .foregroundStyle(theme.textTertiary)

                VStack(spacing: 6) {
                    Text("No results found")
                        .font(.headline)
                        .foregroundStyle(theme.textPrimary)
                    Text("Try adjusting your search or filters")
                        .font(.subheadline)
                        .foregroundStyle(theme.textSecondary)
                }

                Button(action: { vm.clearFilters() }) {
                    Text("Clear Filters")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(theme.accent)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 10)
                        .background(
                            Capsule().strokeBorder(theme.accent, lineWidth: 1.5)
                        )
                }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Delete
    private func deleteExpense(_ expense: Expense) {
        withAnimation {
            context.delete(expense)
            try? context.save()
        }
    }
}

// MARK: - Filter Pill
struct FilterPill: View {
    let title: String
    let isSelected: Bool
    var icon: String? = nil
    var iconColor: Color? = nil
    let theme: AppTheme
    var showRemove: Bool = false
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 5) {
                if let icon {
                    Image(systemName: icon)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(iconColor ?? theme.accent)
                }
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                if showRemove {
                    Image(systemName: "xmark")
                        .font(.caption2.weight(.bold))
                        .opacity(0.7)
                }
            }
            .foregroundStyle(isSelected ? .white : theme.textSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected ? theme.accent : theme.backgroundCard)
                    .overlay(
                        Capsule().strokeBorder(isSelected ? theme.accent : theme.border, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    ExpensesView()
        .withTheme()
        .environment(AppCoordinator.preview)
        .modelContainer(for: Expense.self, inMemory: true)
}
