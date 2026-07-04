//
//  AppInfo.swift
//  convene
//
//  Lightweight app metadata used across marketing / auth surfaces.
//

import Foundation

enum AppInfo {
    static let name = "Convene"

    /// Intentionally empty for now — fill this in once we lock the messaging.
    static let tagline = ""

    static var hasTagline: Bool {
        !tagline.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
