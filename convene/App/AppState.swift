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
    let venueService: VenueService

    var isAuthenticated: Bool { currentUser != nil }

    init(
        authService: AuthService = MockAuthService(),
        venueService: VenueService = MockVenueService()
    ) {
        self.authService = authService
        self.venueService = venueService
    }

    func handleSignedIn(_ user: User) {
        currentUser = user
    }

    func signOut() {
        currentUser = nil
    }
}
