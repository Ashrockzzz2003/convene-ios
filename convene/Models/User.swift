//
//  User.swift
//  convene
//
//  Core domain model for an authenticated account.
//

import Foundation

struct User: Identifiable, Equatable, Codable {
    let id: String
    let email: String
    var displayName: String?

    init(id: String = UUID().uuidString, email: String, displayName: String? = nil) {
        self.id = id
        self.email = email
        self.displayName = displayName
    }
}
