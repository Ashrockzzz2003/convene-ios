//
//  InputFieldStyle.swift
//  convene
//
//  Grouped input card + icon rows shared by every form in the app.
//

import SwiftUI

/// A rounded container that groups related form fields with a hairline border,
/// mirroring the grouped inset look of Apple's own sign-in forms.
struct FieldCard<Content: View>: View {
    @ViewBuilder var content: Content

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
    }

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(Color.conveneField, in: shape)
        .overlay {
            shape.strokeBorder(Color.conveneFieldBorder, lineWidth: 1)
        }
    }
}

/// A single field row with a leading icon that tints to the accent color while
/// the field is focused.
struct FieldRow<Field: View>: View {
    let systemImage: String
    var isActive: Bool = false
    @ViewBuilder var field: Field

    /// Leading inset that aligns a divider with the field's text (past the icon).
    static var textInset: CGFloat { Theme.Spacing.lg + iconWidth + Theme.Spacing.md }
    private static var iconWidth: CGFloat { 22 }

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: systemImage)
                .font(.body)
                .foregroundStyle(isActive ? Color.conveneAccent : Color.conveneTextSecondary)
                .frame(width: Self.iconWidth)
                .animation(.easeInOut(duration: 0.15), value: isActive)

            field
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .frame(height: Theme.Size.fieldHeight)
    }
}

/// Thin inset divider used between rows inside a `FieldCard`.
struct FieldDivider: View {
    var inset: CGFloat = Theme.Spacing.lg

    var body: some View {
        Rectangle()
            .fill(Color.conveneFieldBorder)
            .frame(height: 1)
            .padding(.leading, inset)
    }
}
