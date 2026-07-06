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
    let cabService: CabService

    var isAuthenticated: Bool { currentUser != nil }

    init(
        authService: AuthService = MockAuthService(),
        venueService: VenueService = MockVenueService(),
        cabService: CabService = MockCabService()
    ) {
        self.authService = authService
        self.venueService = venueService
        self.cabService = cabService
    }

    func handleSignedIn(_ user: User) {
        currentUser = user
    }

    func signOut() {
        currentUser = nil
    }
}
