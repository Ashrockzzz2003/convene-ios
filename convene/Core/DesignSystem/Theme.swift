//
//  Theme.swift
//  convene
//
//  Central design tokens for the app. Reference these instead of hard-coding
//  magic numbers so the whole product stays visually consistent as it grows.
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

    /// Corner radius scale (points).
    enum Radius {
        static let sm: CGFloat = 10
        static let md: CGFloat = 14
        static let lg: CGFloat = 20
        static let xl: CGFloat = 28
        static let pill: CGFloat = 999
    }

    /// Standard control sizing.
    enum Size {
        static let controlHeight: CGFloat = 52
        static let fieldHeight: CGFloat = 50
        static let venueCardWidth: CGFloat = 280
    }
}
