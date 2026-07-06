//
//  HubViewModel.swift
//  convene
//
//  Loads venues for the Hub screen.
//

import Observation
import SwiftUI

@Observable
@MainActor
final class HubViewModel {
    var venues: [Venue] = []
    var events: [HubEventItem] = []
    var isLoading = false
    var errorMessage: String?

    func load(using service: VenueService) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        async let venuesTask = service.fetchVenues()
        async let eventsTask = service.fetchUpcomingEvents()

        do {
            let (loadedVenues, loadedEvents) = try await (venuesTask, eventsTask)
            venues = loadedVenues
            events = loadedEvents
        } catch {
            errorMessage = "Couldn't load hub data. Pull to refresh and try again."
        }
    }
}
