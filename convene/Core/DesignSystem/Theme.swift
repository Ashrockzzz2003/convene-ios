//
//  Theme.swift
//  convene
//
//  Central design tokens — Material-inspired spacing, radii, and elevation.
//

import SwiftUI

enum Theme {
    /// Spacing scale (points).
    enum Spacing {
        static let xxs: CGFloat = 2
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
        static let xxxl: CGFloat = 48
    }

    /// Corner radius scale — Google Material 3-ish rounding.
    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 28
        static let pill: CGFloat = 999
    }

    /// Standard control sizing.
    enum Size {
        static let controlHeight: CGFloat = 48
        static let fieldHeight: CGFloat = 48
        static let venueCardWidth: CGFloat = 280
    }

    /// Card elevation shadows.
    enum Shadow {
        static let cardColor = Color.black.opacity(0.10)
        static let cardRadius: CGFloat = 3
        static let cardY: CGFloat = 1

        static let buttonColor = Color.googleBlue.opacity(0.28)
        static let buttonRadius: CGFloat = 4
        static let buttonY: CGFloat = 2
    }
}

extension View {
    /// Elevated list/card surface with a light shadow (Hub cards, etc.).
    func conveneCardSurface(cornerRadius: CGFloat = Theme.Radius.lg) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return background(Color.conveneSurface, in: shape)
            .shadow(color: Theme.Shadow.cardColor, radius: Theme.Shadow.cardRadius, x: 0, y: Theme.Shadow.cardY)
    }

    /// Flat bordered surface for forms — no shadow.
    func conveneFormSurface(cornerRadius: CGFloat = Theme.Radius.lg) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return background(Color.conveneSurface, in: shape)
            .overlay { shape.strokeBorder(Color.conveneFieldBorder, lineWidth: 1) }
    }
}
