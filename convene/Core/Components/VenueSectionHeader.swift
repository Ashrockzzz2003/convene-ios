//
//  VenueSectionHeader.swift
//  convene
//

import SwiftUI

struct VenueSectionHeader: View {
    let title: String
    var count: Int?
    var systemImage: String?
    var actionTitle: String?
    let action: (() -> Void)?

    init(
        _ title: String,
        count: Int? = nil,
        systemImage: String? = nil,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.count = count
        self.systemImage = systemImage
        self.actionTitle = actionTitle
        self.action = action
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if let systemImage {
                Image(systemName: systemImage)
                    .foregroundStyle(Color.conveneAccent)
            }

            Text(title)
                .font(.headline)
                .foregroundStyle(Color.conveneTextPrimary)

            if let count {
                Text("\(count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.conveneTextSecondary)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Color.conveneField, in: Capsule())
            }

            Spacer()

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.medium))
                    .tint(Color.conveneAccent)
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
    }
}
