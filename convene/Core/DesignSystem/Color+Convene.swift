//
//  Color+Convene.swift
//  convene
//
//  Semantic color palette. Prefer these named colors over inline literals so
//  theming (and dark mode) stays consistent across every screen.
//

import SwiftUI
import UIKit

extension Color {
    /// Primary brand accent — brighter in dark mode so it reads well as a
    /// foreground (logo, links, icons) against a dark background.
    static let conveneAccent = Color(
        light: Color(red: 0.051, green: 0.580, blue: 0.533),
        dark: Color(red: 0.176, green: 0.831, blue: 0.749)
    )

    /// Readable label/icon color to place *on top of* `conveneAccent` fills.
    /// White works on the darker light-mode teal; a near-black teal keeps
    /// contrast high on the brighter dark-mode teal.
    static let conveneOnAccent = Color(
        light: .white,
        dark: Color(red: 0.027, green: 0.122, blue: 0.106)
    )

    /// Screen background.
    static let conveneBackground = Color(uiColor: .systemBackground)

    /// Grouped / elevated surface background.
    static let conveneSurface = Color(uiColor: .secondarySystemBackground)

    /// Input field fill.
    static let conveneField = Color(uiColor: .systemGray6)

    /// Border for input fields / cards — kept intentionally visible in dark mode
    /// where the fill would otherwise blend into the background.
    static let conveneFieldBorder = Color(
        light: Color.black.opacity(0.10),
        dark: Color.white.opacity(0.16)
    )

    /// Hairline separators.
    static let conveneSeparator = Color(uiColor: .separator)

    static let conveneTextPrimary = Color(uiColor: .label)
    static let conveneTextSecondary = Color(uiColor: .secondaryLabel)
    static let conveneTextTertiary = Color(uiColor: .tertiaryLabel)
}

extension Color {
    /// Convenience initializer for light/dark adaptive colors.
    init(light: Color, dark: Color) {
        self = Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}
