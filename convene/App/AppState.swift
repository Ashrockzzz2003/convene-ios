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
    let eventService: EventService
    let cabService: CabService
    let accommodationService: AccommodationService
    let financeService: FinanceService
    let posterService: PosterService
    let staffService: StaffService
    let statusUpdateService: StatusUpdateService
    let notifyService: NotifyService

    var isAuthenticated: Bool { currentUser != nil }

    init(
        authService: AuthService = MockAuthService(),
        venueService: VenueService = MockVenueService(),
        eventService: EventService = MockEventService(),
        cabService: CabService = MockCabService(),
        accommodationService: AccommodationService = MockAccommodationService(),
        financeService: FinanceService = MockFinanceService(),
        posterService: PosterService = MockPosterService(),
        staffService: StaffService = MockStaffService(),
        statusUpdateService: StatusUpdateService = MockStatusUpdateService(),
        notifyService: NotifyService = MockNotifyService()
    ) {
        self.authService = authService
        self.venueService = venueService
        self.eventService = eventService
        self.cabService = cabService
        self.accommodationService = accommodationService
        self.financeService = financeService
        self.posterService = posterService
        self.staffService = staffService
        self.statusUpdateService = statusUpdateService
        self.notifyService = notifyService
    }

    func handleSignedIn(_ user: User) {
        currentUser = user
    }

    func signOut() {
        currentUser = nil
    }
}
