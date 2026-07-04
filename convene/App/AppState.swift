//
//  AppState.swift
//  convene
//
//  Global, observable session state shared through the SwiftUI environment.
//

import Observation
import SwiftUI

@Observable
final class AppState {
    private(set) var currentUser: User?

    let authService: AuthService

    var isAuthenticated: Bool { currentUser != nil }

    init(authService: AuthService = MockAuthService()) {
        self.authService = authService
    }

    func handleSignedIn(_ user: User) {
        currentUser = user
    }

    func signOut() {
        currentUser = nil
    }
}
