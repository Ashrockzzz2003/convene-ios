//
//  Color+Convene.swift
//  convene
//
//  Semantic color palette — Google Material-inspired blues, surfaces, and text.
//

import SwiftUI
import UIKit

extension Color {
    // MARK: - Google brand

    static let googleBlue = Color(red: 0.102, green: 0.451, blue: 0.910)   // #1A73E8
    static let googleRed = Color(red: 0.918, green: 0.263, blue: 0.208)    // #EA4335
    static let googleYellow = Color(red: 0.984, green: 0.737, blue: 0.016) // #FBBC04
    static let googleGreen = Color(red: 0.204, green: 0.659, blue: 0.325)  // #34A853

    /// Primary brand accent — Google Blue.
    static let conveneAccent = Color(
        light: googleBlue,
        dark: Color(red: 0.541, green: 0.706, blue: 0.973) // #8AB4F8
    )

    /// Label/icon color on top of accent fills.
    static let conveneOnAccent = Color(
        light: .white,
        dark: Color(red: 0.063, green: 0.094, blue: 0.156) // #101828
    )

    /// Screen background.
    static let conveneBackground = Color(
        light: Color(red: 0.973, green: 0.976, blue: 0.980), // #F8F9FA
        dark: Color(red: 0.125, green: 0.129, blue: 0.141)  // #202124
    )

    /// Elevated card / grouped surface.
    static let conveneSurface = Color(
        light: .white,
        dark: Color(red: 0.188, green: 0.192, blue: 0.204) // #303134
    )

    /// Input field fill.
    static let conveneField = Color(
        light: .white,
        dark: Color(red: 0.235, green: 0.251, blue: 0.263) // #3C4043
    )

    /// Borders for fields and cards.
    static let conveneFieldBorder = Color(
        light: Color(red: 0.855, green: 0.863, blue: 0.878), // #DADCE0
        dark: Color(red: 0.373, green: 0.388, blue: 0.404)  // #5F6368
    )

    /// Hairline separators.
    static let conveneSeparator = Color(
        light: Color(red: 0.855, green: 0.863, blue: 0.878),
        dark: Color(red: 0.373, green: 0.388, blue: 0.404)
    )

    static let conveneTextPrimary = Color(
        light: Color(red: 0.125, green: 0.129, blue: 0.141), // #202124
        dark: Color(red: 0.910, green: 0.918, blue: 0.929)  // #E8EAED
    )

    static let conveneTextSecondary = Color(
        light: Color(red: 0.373, green: 0.388, blue: 0.404), // #5F6368
        dark: Color(red: 0.604, green: 0.627, blue: 0.651)  // #9AA0A6
    )

    static let conveneTextTertiary = Color(
        light: Color(red: 0.604, green: 0.627, blue: 0.651), // #9AA0A6
        dark: Color(red: 0.471, green: 0.490, blue: 0.510)
    )
}

extension Color {
    /// Convenience initializer for light/dark adaptive colors.
    init(light: Color, dark: Color) {
        self = Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }
}
