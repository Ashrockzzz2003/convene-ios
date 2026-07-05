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
    var isLoading = false
    var errorMessage: String?

    func loadVenues(using service: VenueService) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            venues = try await service.fetchVenues()
        } catch {
            errorMessage = "Couldn't load venues. Pull to refresh and try again."
        }
    }
}
