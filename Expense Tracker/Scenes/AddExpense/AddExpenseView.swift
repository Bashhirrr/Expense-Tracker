//
//  AddExpenseView.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 02/03/2026.
//

//import SwiftUI
//import SwiftData
//import PhotosUI
//
//struct AddExpenseView: View {
//
//    // MARK: - Environment
//    @Environment(\.modelContext) private var context
//    @Environment(\.dismiss) private var dismiss
//    @Environment(\.themeManager) var themeManager
//
//    // MARK: - State
//    @State private var vm = AddExpenseViewModel()
//    @FocusState private var amountFocused: Bool
//
//    // MARK: - Optional expense for edit mode
//    var expenseToEdit: Expense? = nil
//
//    private var theme: AppTheme { themeManager.current }
//
//    var body: some View {
//        NavigationStack {
//            ZStack(alignment: .bottom) {
//
//                theme.backgroundPrimary.ignoresSafeArea()
//
//                ScrollView(showsIndicators: false) {
//                    VStack(spacing: 0) {
//
//                        // MARK: Amount Input
//                        amountSection
//
//                        // MARK: Form Fields
//                        VStack(spacing: 12) {
//                            titleField
//                            dateField
//                            categorySection
//                            paymentMethodSection
//                            notesField
//                            receiptSection
//                        }
//                        .padding(.horizontal, 16)
//                        .padding(.top, 24)
//                        .padding(.bottom, 120)
//                    }
//                }
//                .scrollDismissesKeyboard(.interactively)
//
//                // MARK: Confirm Button (sticky bottom)
//                confirmButton
//                    .padding(.horizontal, 16)
//                    .padding(.bottom, 32)
//                    .background(
//                        LinearGradient(
//                            colors: [theme.backgroundPrimary.opacity(0), theme.backgroundPrimary],
//                            startPoint: .top,
//                            endPoint: .bottom 
//                        )
//                        .frame(height: 120)
//                        .allowsHitTesting(false),
//                        alignment: .bottom
//                    )
//            }
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .principal) {
//                    Text(vm.sheetTitle.uppercased())
//                        .font(.caption.weight(.semibold))
//                        .foregroundStyle(theme.textSecondary)
//                        .kerning(1.5)
//                }
//                ToolbarItem(placement: .topBarLeading) {
//                    Button("Cancel") { dismiss() }
//                        .foregroundStyle(theme.textSecondary)
//                }
//                // "Done" key above decimal keyboard
//                ToolbarItem(placement: .keyboard) {
//                    HStack {
//                        Spacer()
//                        Button("Done") { amountFocused = false }
//                            .foregroundStyle(theme.accent)
//                            .fontWeight(.semibold)
//                    }
//                }
//            }
//            .alert("Missing Info", isPresented: $vm.showValidationError) {
//                Button("OK", role: .cancel) {}
//            } message: {
//                Text(vm.validationMessage)
//            }
//            .sheet(isPresented: $vm.showDatePicker) { datePicker }
//            .sheet(isPresented: $vm.showAllCategories) { allCategoriesSheet }
//            .onChange(of: vm.selectedPhotoItem) {
//                Task { await vm.loadPhoto() }
//            }
//            .onAppear {
//                if let expense = expenseToEdit {
//                    vm.load(expense: expense)
//                } else {
//                    // Auto-focus amount field when sheet opens
//                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
//                        amountFocused = true
//                    }
//                }
//            }
//        }
//        .preferredColorScheme(.dark)
//    }
//
//    // MARK: - Amount Section
//    // Invisible TextField drives the keyboard. Styled Text + $ prefix display the value centred.
//    private var amountSection: some View {
//        VStack(spacing: 8) {
//            ZStack {
//                // Invisible full-width TextField — owns the keyboard and cursor
//                TextField("", text: $vm.amountText)
//                    .keyboardType(.decimalPad)
//                    .foregroundStyle(.clear)
//                    .tint(.clear)
//                    .focused($amountFocused)
//                    .onChange(of: vm.amountText) { _, newValue in
//                        var filtered = newValue.filter { $0.isNumber || $0 == "." }
//                        let parts = filtered.components(separatedBy: ".")
//                        if parts.count > 2 { filtered = parts[0] + "." + parts[1] }
//                        if parts.count == 2, parts[1].count > 2 {
//                            filtered = parts[0] + "." + String(parts[1].prefix(2))
//                        }
//                        if filtered != newValue { vm.amountText = filtered }
//                    }
//
//                // Centred visual display — $ prefix + big number
//                HStack(alignment: .firstTextBaseline, spacing: 4) {
//                    Text("$")
//                        .font(.system(size: 32, weight: .light))
//                        .foregroundStyle(theme.textSecondary)
//                    Text(vm.amountText.isEmpty ? "0.00" : vm.amountText)
//                        .font(.system(size: 64, weight: .bold, design: .rounded))
//                        .foregroundStyle(vm.amountText.isEmpty ? theme.textTertiary : theme.textPrimary)
//                        .lineLimit(1)
//                        .minimumScaleFactor(0.4)
//                        .contentTransition(.numericText())
//                        .animation(.spring(response: 0.3), value: vm.amountText)
//                }
//                .allowsHitTesting(false)
//            }
//
//            Text(amountFocused ? "Tap 'Done' when finished" : "Tap to enter amount")
//                .font(.subheadline)
//                .foregroundStyle(theme.textTertiary)
//                .animation(.easeInOut(duration: 0.2), value: amountFocused)
//        }
//        .frame(maxWidth: .infinity)
//        .padding(.top, 16)
//        .padding(.bottom, 28)
//        .padding(.horizontal, 16)
//        .contentShape(Rectangle())
//        .onTapGesture { amountFocused = true }
//    }
//
//    // MARK: - Title Field
//    private var titleField: some View {
//        FormRowView(icon: "tag.fill", iconColor: theme.accent) {
//            VStack(alignment: .leading, spacing: 4) {
//                Text("Title")
//                    .font(.caption)
//                    .foregroundStyle(theme.textTertiary)
//                TextField("What did you spend on?", text: $vm.title)
//                    .font(.subheadline)
//                    .foregroundStyle(theme.textPrimary)
//                    .submitLabel(.done)
//            }
//        }
//    }
//
//    // MARK: - Date Field
//    private var dateField: some View {
//        Button(action: { vm.showDatePicker = true }) {
//            FormRowView(icon: "calendar", iconColor: theme.accent) {
//                HStack {
//                    VStack(alignment: .leading, spacing: 4) {
//                        Text("Date")
//                            .font(.caption)
//                            .foregroundStyle(theme.textTertiary)
//                        Text(vm.date.addExpenseDisplay)
//                            .font(.subheadline)
//                            .foregroundStyle(theme.textPrimary)
//                    }
//                    Spacer()
//                    Image(systemName: "chevron.right")
//                        .font(.caption.weight(.semibold))
//                        .foregroundStyle(theme.textTertiary)
//                }
//            }
//        }
//        .buttonStyle(.plain)
//    }
//
//    // MARK: - Category Section
//    private var categorySection: some View {
//        VStack(alignment: .leading, spacing: 12) {
//            HStack {
//                Text("Category")
//                    .font(.caption)
//                    .foregroundStyle(theme.textTertiary)
//                Spacer()
//                Button("View All") { vm.showAllCategories = true }
//                    .font(.caption.weight(.semibold))
//                    .foregroundStyle(theme.accent)
//            }
//            .padding(.horizontal, 16)
//
//            ScrollView(.horizontal, showsIndicators: false) {
//                HStack(spacing: 12) {
//                    ForEach(ExpenseCategory.allCases.prefix(6)) { cat in
//                        CategoryChip(category: cat, isSelected: vm.category == cat, theme: theme) {
//                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
//                                vm.category = cat
//                            }
//                        }
//                    }
//                }
//                .padding(.horizontal, 16)
//            }
//        }
//        .padding(.vertical, 16)
//        .background(
//            RoundedRectangle(cornerRadius: 16, style: .continuous)
//                .fill(theme.backgroundCard)
//                .overlay(
//                    RoundedRectangle(cornerRadius: 16, style: .continuous)
//                        .strokeBorder(theme.border, lineWidth: 1)
//                )
//        )
//    }
//
//    // MARK: - Payment Method
//    private var paymentMethodSection: some View {
//        FormRowView(icon: "creditcard.fill", iconColor: theme.accent) {
//            VStack(alignment: .leading, spacing: 10) {
//                Text("Payment Method")
//                    .font(.caption)
//                    .foregroundStyle(theme.textTertiary)
//                HStack(spacing: 10) {
//                    ForEach(PaymentMethod.allCases) { method in
//                        PaymentMethodChip(method: method, isSelected: vm.paymentMethod == method, theme: theme) {
//                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
//                                vm.paymentMethod = method
//                            }
//                        }
//                    }
//                }
//            }
//        }
//    }
//
//    // MARK: - Notes Field
//    private var notesField: some View {
//        FormRowView(icon: "text.alignleft", iconColor: theme.accent) {
//            VStack(alignment: .leading, spacing: 4) {
//                Text("Notes")
//                    .font(.caption)
//                    .foregroundStyle(theme.textTertiary)
//                TextField("What was this for? (optional)", text: $vm.notes, axis: .vertical)
//                    .font(.subheadline)
//                    .foregroundStyle(theme.textPrimary)
//                    .lineLimit(3)
//            }
//        }
//    }
//
//    // MARK: - Receipt Section
//    private var receiptSection: some View {
//        FormRowView(icon: "camera.fill", iconColor: theme.accent) {
//            VStack(alignment: .leading, spacing: 10) {
//                Text("Receipt")
//                    .font(.caption)
//                    .foregroundStyle(theme.textTertiary)
//
//                if let data = vm.receiptImageData, let uiImage = UIImage(data: data) {
//                    HStack(spacing: 12) {
//                        Image(uiImage: uiImage)
//                            .resizable()
//                            .scaledToFill()
//                            .frame(width: 64, height: 64)
//                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
//                        VStack(alignment: .leading, spacing: 6) {
//                            Text("Receipt added")
//                                .font(.subheadline.weight(.medium))
//                                .foregroundStyle(theme.textPrimary)
//                            Button("Remove") { withAnimation { vm.receiptImageData = nil } }
//                                .font(.caption)
//                                .foregroundStyle(theme.negative)
//                        }
//                        Spacer()
//                    }
//                } else {
//                    PhotosPicker(selection: $vm.selectedPhotoItem, matching: .images) {
//                        HStack(spacing: 8) {
//                            Image(systemName: "plus.circle.fill").foregroundStyle(theme.accent)
//                            Text("Add Receipt Photo")
//                                .font(.subheadline)
//                                .foregroundStyle(theme.textSecondary)
//                        }
//                    }
//                }
//            }
//        }
//    }
//
//    // MARK: - Confirm Button
//    private var confirmButton: some View {
//        Button(action: {
//            amountFocused = false
//            if vm.save(context: context) { dismiss() }
//        }) {
//            HStack(spacing: 10) {
//                if vm.isSaving {
//                    ProgressView().tint(.white)
//                } else {
//                    Image(systemName: "checkmark.circle.fill")
//                    Text(vm.confirmButtonTitle).font(.headline)
//                }
//            }
//            .foregroundStyle(.white)
//            .frame(maxWidth: .infinity)
//            .padding(.vertical, 17)
//            .background(
//                RoundedRectangle(cornerRadius: 16, style: .continuous)
//                    .fill(vm.isValidAmount ? theme.accent : theme.accent.opacity(0.35))
//            )
//        }
//        .animation(.easeInOut(duration: 0.2), value: vm.isValidAmount)
//    }
//
//    // MARK: - Date Picker Sheet
//    private var datePicker: some View {
//        NavigationStack {
//            DatePicker("", selection: $vm.date, in: ...Date.now, displayedComponents: [.date])
//                .datePickerStyle(.graphical)
//                .tint(theme.accent)
//                .padding()
//                .background(theme.backgroundPrimary)
//                .navigationTitle("Select Date")
//                .navigationBarTitleDisplayMode(.inline)
//                .toolbar {
//                    ToolbarItem(placement: .topBarTrailing) {
//                        Button("Done") { vm.showDatePicker = false }.foregroundStyle(theme.accent)
//                    }
//                }
//        }
//        .preferredColorScheme(.dark)
//        .presentationDetents([.medium])
//    }
//
//    // MARK: - All Categories Sheet
//    private var allCategoriesSheet: some View {
//        NavigationStack {
//            ZStack {
//                theme.backgroundPrimary.ignoresSafeArea()
//                LazyVGrid(
//                    columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
//                    spacing: 16
//                ) {
//                    ForEach(ExpenseCategory.allCases) { cat in
//                        CategoryChip(category: cat, isSelected: vm.category == cat, theme: theme, style: .large) {
//                            vm.category = cat
//                            vm.showAllCategories = false
//                        }
//                    }
//                }
//                .padding(16)
//            }
//            .navigationTitle("Select Category")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .topBarTrailing) {
//                    Button("Done") { vm.showAllCategories = false }.foregroundStyle(theme.accent)
//                }
//            }
//        }
//        .preferredColorScheme(.dark)
//        .presentationDetents([.medium, .large])
//    }
//}
//
//// MARK: - FormRowView
//struct FormRowView<Content: View>: View {
//    let icon: String
//    let iconColor: Color
//    @ViewBuilder let content: () -> Content
//    @Environment(\.themeManager) var themeManager
//
//    var body: some View {
//        let theme = themeManager.current
//        HStack(alignment: .top, spacing: 14) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 10, style: .continuous)
//                    .fill(iconColor.opacity(0.15))
//                    .frame(width: 38, height: 38)
//                Image(systemName: icon)
//                    .font(.system(size: 16))
//                    .foregroundStyle(iconColor)
//            }
//            .padding(.top, 2)
//            content().frame(maxWidth: .infinity, alignment: .leading)
//        }
//        .padding(16)
//        .background(
//            RoundedRectangle(cornerRadius: 16, style: .continuous)
//                .fill(theme.backgroundCard)
//                .overlay(
//                    RoundedRectangle(cornerRadius: 16, style: .continuous)
//                        .strokeBorder(theme.border, lineWidth: 1)
//                )
//        )
//    }
//}
//
//// MARK: - CategoryChip
//enum CategoryChipStyle { case compact, large }
//
//struct CategoryChip: View {
//    let category: ExpenseCategory
//    let isSelected: Bool
//    let theme: AppTheme
//    var style: CategoryChipStyle = .compact
//    let onTap: () -> Void
//
//    var body: some View {
//        Button(action: onTap) {
//            VStack(spacing: style == .large ? 10 : 6) {
//                ZStack {
//                    Circle()
//                        .fill(isSelected ? category.color : category.color.opacity(0.15))
//                        .frame(width: style == .large ? 52 : 44, height: style == .large ? 52 : 44)
//                    Image(systemName: category.icon)
//                        .font(.system(size: style == .large ? 22 : 18))
//                        .foregroundStyle(isSelected ? .white : category.color)
//                }
//                Text(category.rawValue.components(separatedBy: " ").first ?? category.rawValue)
//                    .font(.caption)
//                    .foregroundStyle(isSelected ? theme.textPrimary : theme.textSecondary)
//                    .lineLimit(1)
//            }
//            .padding(style == .large ? 12 : 8)
//            .background(
//                RoundedRectangle(cornerRadius: 14, style: .continuous)
//                    .fill(isSelected ? category.color.opacity(0.1) : Color.clear)
//                    .overlay(
//                        RoundedRectangle(cornerRadius: 14, style: .continuous)
//                            .strokeBorder(isSelected ? category.color.opacity(0.5) : Color.clear, lineWidth: 1.5)
//                    )
//            )
//        }
//        .buttonStyle(.plain)
//    }
//}
//
//// MARK: - PaymentMethodChip
//struct PaymentMethodChip: View {
//    let method: PaymentMethod
//    let isSelected: Bool
//    let theme: AppTheme
//    let onTap: () -> Void
//
//    var body: some View {
//        Button(action: onTap) {
//            HStack(spacing: 6) {
//                Image(systemName: method.icon).font(.caption.weight(.semibold))
//                Text(method.rawValue).font(.caption.weight(.semibold))
//            }
//            .foregroundStyle(isSelected ? .white : theme.textSecondary)
//            .padding(.horizontal, 14)
//            .padding(.vertical, 8)
//            .background(
//                Capsule()
//                    .fill(isSelected ? method.color : theme.backgroundSecondary)
//                    .overlay(Capsule().strokeBorder(isSelected ? method.color : theme.border, lineWidth: 1))
//            )
//        }
//        .buttonStyle(.plain)
//        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
//    }
//}
//
//
//// MARK: - Preview
////#Preview {
////    AddExpenseView()
////        .withTheme()
////        .modelContainer(for: Expense.self, inMemory: true)
////}
///
///
///
//
//  AddExpenseView.swift
//  Expense Tracker
//

import SwiftUI
import SwiftData
import PhotosUI

struct AddExpenseView: View {

    // MARK: - Environment
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themeManager) var themeManager

    // MARK: - State
    @State private var vm = AddExpenseViewModel()
    @FocusState private var amountFocused: Bool

    // MARK: - Optional expense for edit mode
    var expenseToEdit: Expense? = nil

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {

                theme.backgroundPrimary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // MARK: Amount Input
                        amountSection

                        // MARK: Form Fields
                        VStack(spacing: 12) {
                            titleField
                            dateField
                            categorySection
                            paymentMethodSection
                            notesField
                            receiptSection
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 24)
                        .padding(.bottom, 120)
                    }
                }
                .scrollDismissesKeyboard(.interactively)

                // MARK: Confirm Button (sticky bottom)
                confirmButton
                    .padding(.horizontal, 16)
                    .padding(.bottom, 32)
                    .background(
                        LinearGradient(
                            colors: [theme.backgroundPrimary.opacity(0), theme.backgroundPrimary],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 120)
                        .allowsHitTesting(false),
                        alignment: .bottom
                    )
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(vm.sheetTitle.uppercased())
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.textSecondary)
                        .kerning(1.5)
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(theme.textSecondary)
                }
                // "Done" key above decimal keyboard
                ToolbarItem(placement: .keyboard) {
                    HStack {
                        Spacer()
                        Button("Done") { amountFocused = false }
                            .foregroundStyle(theme.accent)
                            .fontWeight(.semibold)
                    }
                }
            }
            .sheet(isPresented: $vm.showDatePicker) { datePicker }
            .sheet(isPresented: $vm.showAllCategories) { allCategoriesSheet }
            .onChange(of: vm.selectedPhotoItem) {
                Task { await vm.loadPhoto() }
            }
            .onAppear {
                if let expense = expenseToEdit {
                    vm.load(expense: expense)
                } else {
                    // Auto-focus amount field when sheet opens
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                        amountFocused = true
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Amount Section
    // Invisible TextField drives the keyboard. Styled Text + $ prefix display the value centred.
    private var amountSection: some View {
        VStack(spacing: 8) {
            ZStack {
                // Invisible full-width TextField — owns the keyboard and cursor
                TextField("", text: $vm.amountText)
                    .keyboardType(.decimalPad)
                    .foregroundStyle(.clear)
                    .tint(.clear)
                    .focused($amountFocused)
                    .onChange(of: vm.amountText) { _, newValue in
                        var filtered = newValue.filter { $0.isNumber || $0 == "." }
                        let parts = filtered.components(separatedBy: ".")
                        if parts.count > 2 { filtered = parts[0] + "." + parts[1] }
                        if parts.count == 2, parts[1].count > 2 {
                            filtered = parts[0] + "." + String(parts[1].prefix(2))
                        }
                        if filtered != newValue { vm.amountText = filtered }
                    }

                // Centred visual display — $ prefix + big number
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(CurrencyManager.symbol)
                        .font(.system(size: 32, weight: .light))
                        .foregroundStyle(theme.textSecondary)
                    Text(vm.amountText.isEmpty ? "0.00" : vm.amountText)
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .foregroundStyle(vm.amountText.isEmpty ? theme.textTertiary : theme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.3), value: vm.amountText)
                }
                .allowsHitTesting(false)
            }

            Text(amountFocused ? "Tap 'Done' when finished" : "Tap to enter amount")
                .font(.subheadline)
                .foregroundStyle(theme.textTertiary)
                .animation(.easeInOut(duration: 0.2), value: amountFocused)

            if let err = vm.amountError {
                fieldError(err)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 16)
        .padding(.bottom, 28)
        .padding(.horizontal, 16)
        .contentShape(Rectangle())
        .onTapGesture { amountFocused = true }
    }

    // MARK: - Title Field
    private var titleField: some View {
        FormRowView(icon: "tag.fill", iconColor: theme.accent) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Title")
                    .font(.caption)
                    .foregroundStyle(theme.textTertiary)
                TextField("What did you spend on?", text: $vm.title)
                    .font(.subheadline)
                    .foregroundStyle(theme.textPrimary)
                    .submitLabel(.done)
                    .onChange(of: vm.title) { _, _ in vm.onTitleChanged() }
                if let err = vm.titleError {
                    fieldError(err)
                        .padding(.top, 2)
                }
            }
        }
    }

    // MARK: - Date Field
    private var dateField: some View {
        Button(action: { vm.showDatePicker = true }) {
            FormRowView(icon: "calendar", iconColor: theme.accent) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Date")
                            .font(.caption)
                            .foregroundStyle(theme.textTertiary)
                        Text(vm.date.addExpenseDisplay)
                            .font(.subheadline)
                            .foregroundStyle(theme.textPrimary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.textTertiary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Category Section
    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Category")
                    .font(.caption)
                    .foregroundStyle(theme.textTertiary)
                Spacer()
                Button("View All") { vm.showAllCategories = true }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.accent)
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(ExpenseCategory.allCases.prefix(6)) { cat in
                        CategoryChip(category: cat, isSelected: vm.category == cat, theme: theme) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                vm.category = cat
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(theme.border, lineWidth: 1)
                )
        )
    }

    // MARK: - Payment Method
    private var paymentMethodSection: some View {
        FormRowView(icon: "creditcard.fill", iconColor: theme.accent) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Payment Method")
                    .font(.caption)
                    .foregroundStyle(theme.textTertiary)
                HStack(spacing: 10) {
                    ForEach(PaymentMethod.allCases) { method in
                        PaymentMethodChip(method: method, isSelected: vm.paymentMethod == method, theme: theme) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                vm.paymentMethod = method
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Notes Field
    private var notesField: some View {
        FormRowView(icon: "text.alignleft", iconColor: theme.accent) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Notes")
                    .font(.caption)
                    .foregroundStyle(theme.textTertiary)
                TextField("What was this for? (optional)", text: $vm.notes, axis: .vertical)
                    .font(.subheadline)
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(3)
            }
        }
    }

    // MARK: - Receipt Section
    private var receiptSection: some View {
        FormRowView(icon: "camera.fill", iconColor: theme.accent) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Receipt")
                    .font(.caption)
                    .foregroundStyle(theme.textTertiary)

                if let data = vm.receiptImageData, let uiImage = UIImage(data: data) {
                    HStack(spacing: 12) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 64, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Receipt added")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(theme.textPrimary)
                            Button("Remove") { withAnimation { vm.receiptImageData = nil } }
                                .font(.caption)
                                .foregroundStyle(theme.negative)
                        }
                        Spacer()
                    }
                } else {
                    PhotosPicker(selection: $vm.selectedPhotoItem, matching: .images) {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.circle.fill").foregroundStyle(theme.accent)
                            Text("Add Receipt Photo")
                                .font(.subheadline)
                                .foregroundStyle(theme.textSecondary)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Confirm Button
    private var confirmButton: some View {
        Button(action: {
            amountFocused = false
            if vm.save(context: context) { dismiss() }
        }) {
            HStack(spacing: 10) {
                if vm.isSaving {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                    Text(vm.confirmButtonTitle).font(.headline)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(vm.canConfirm ? theme.accent : theme.accent.opacity(0.35))
            )
        }
        .animation(.easeInOut(duration: 0.2), value: vm.canConfirm)
    }

    // MARK: - Date Picker Sheet
    private var datePicker: some View {
        NavigationStack {
            DatePicker("", selection: $vm.date, in: ...Date.now, displayedComponents: [.date])
                .datePickerStyle(.graphical)
                .tint(theme.accent)
                .padding()
                .background(theme.backgroundPrimary)
                .navigationTitle("Select Date")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") { vm.showDatePicker = false }.foregroundStyle(theme.accent)
                    }
                }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium])
    }

    // MARK: - All Categories Sheet
    private var allCategoriesSheet: some View {
        NavigationStack {
            ZStack {
                theme.backgroundPrimary.ignoresSafeArea()
                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                    spacing: 16
                ) {
                    ForEach(ExpenseCategory.allCases) { cat in
                        CategoryChip(category: cat, isSelected: vm.category == cat, theme: theme, style: .large) {
                            vm.category = cat
                            vm.showAllCategories = false
                        }
                    }
                }
                .padding(16)
            }
            .navigationTitle("Select Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { vm.showAllCategories = false }.foregroundStyle(theme.accent)
                }
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
    }

    // MARK: - Inline field error
    @ViewBuilder
    private func fieldError(_ message: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.circle.fill")
                .font(.caption)
            Text(message)
                .font(.caption)
        }
        .foregroundStyle(theme.negative)
        .frame(maxWidth: .infinity, alignment: .center)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}

// MARK: - FormRowView
struct FormRowView<Content: View>: View {
    let icon: String
    let iconColor: Color
    @ViewBuilder let content: () -> Content
    @Environment(\.themeManager) var themeManager

    var body: some View {
        let theme = themeManager.current
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundStyle(iconColor)
            }
            .padding(.top, 2)
            content().frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(theme.border, lineWidth: 1)
                )
        )
    }
}

// MARK: - CategoryChip
enum CategoryChipStyle { case compact, large }

struct CategoryChip: View {
    let category: ExpenseCategory
    let isSelected: Bool
    let theme: AppTheme
    var style: CategoryChipStyle = .compact
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: style == .large ? 10 : 6) {
                ZStack {
                    Circle()
                        .fill(isSelected ? category.color : category.color.opacity(0.15))
                        .frame(width: style == .large ? 52 : 44, height: style == .large ? 52 : 44)
                    Image(systemName: category.icon)
                        .font(.system(size: style == .large ? 22 : 18))
                        .foregroundStyle(isSelected ? .white : category.color)
                }
                Text(category.rawValue.components(separatedBy: " ").first ?? category.rawValue)
                    .font(.caption)
                    .foregroundStyle(isSelected ? theme.textPrimary : theme.textSecondary)
                    .lineLimit(1)
            }
            .padding(style == .large ? 12 : 8)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? category.color.opacity(0.1) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(isSelected ? category.color.opacity(0.5) : Color.clear, lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - PaymentMethodChip
struct PaymentMethodChip: View {
    let method: PaymentMethod
    let isSelected: Bool
    let theme: AppTheme
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Image(systemName: method.icon).font(.caption.weight(.semibold))
                Text(method.rawValue).font(.caption.weight(.semibold))
            }
            .foregroundStyle(isSelected ? .white : theme.textSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected ? method.color : theme.backgroundSecondary)
                    .overlay(Capsule().strokeBorder(isSelected ? method.color : theme.border, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

#Preview {
    AddExpenseView()
        .withTheme()
        .modelContainer(for: Expense.self, inMemory: true)
}
