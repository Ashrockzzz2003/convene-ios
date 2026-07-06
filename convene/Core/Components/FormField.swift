//
//  FormField.swift
//  convene
//
//  Material-style labeled form field — label above, outlined control below.
//

import SwiftUI

struct FormField<Content: View>: View {
    let label: String
    var isOptional: Bool = false
    @ViewBuilder var content: Content

    private var fieldShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.xs) {
                Text(label)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.conveneTextPrimary)

                if isOptional {
                    Text("(optional)")
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextTertiary)
                }
            }

            content
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.conveneField, in: fieldShape)
                .overlay {
                    fieldShape.strokeBorder(Color.conveneFieldBorder, lineWidth: 1)
                }
        }
    }
}

/// Wraps a block of form fields in a single elevated card.
struct FormSectionCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            Text(title)
                .font(.title3.weight(.medium))
                .foregroundStyle(Color.conveneTextPrimary)

            content
        }
        .padding(Theme.Spacing.lg)
        .conveneFormSurface()
    }
}
