//
//  AuthTextField.swift
//  Expense Tracker
//
//  Created by WB-DB-L12216 on 05/03/2026.
//

//
//  AuthTextField.swift
//  Expense Tracker
//

import SwiftUI

struct AuthTextField<TrailingButton: View>: View {

    let placeholder: String
    @Binding var text: String
    var icon: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    let theme: AppTheme
    @ViewBuilder var trailingButton: () -> TrailingButton

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundStyle(isFocused ? theme.accent : theme.textTertiary)
                .frame(width: 20)
                .animation(.easeInOut(duration: 0.2), value: isFocused)

            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(keyboardType)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(keyboardType == .emailAddress ? .never : .words)
                }
            }
            .font(.subheadline)
            .foregroundStyle(theme.textPrimary)
            .focused($isFocused)

            trailingButton()
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(theme.backgroundCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            isFocused ? theme.accent.opacity(0.6) : theme.border,
                            lineWidth: isFocused ? 1.5 : 1
                        )
                )
        )
        .animation(.easeInOut(duration: 0.2), value: isFocused)
        .contentShape(Rectangle())
        .onTapGesture { isFocused = true }
    }
}

// Convenience init when there's no trailing button
extension AuthTextField where TrailingButton == EmptyView {
    init(
        placeholder: String,
        text: Binding<String>,
        icon: String,
        keyboardType: UIKeyboardType = .default,
        isSecure: Bool = false,
        theme: AppTheme
    ) {
        self.placeholder  = placeholder
        self._text        = text
        self.icon         = icon
        self.keyboardType = keyboardType
        self.isSecure     = isSecure
        self.theme        = theme
        self.trailingButton = { EmptyView() }
    }
}
