//
//  VenueDetailViewModel.swift
//  convene
//

import Observation
import SwiftUI

@Observable
@MainActor
final class VenueDetailViewModel {
    let venueId: UUID

    var detail: VenueDetail?
    var isLoading = false
    var errorMessage: String?

    init(venueId: UUID) {
        self.venueId = venueId
    }

    func load(using service: VenueService) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            detail = try await service.fetchVenueDetail(id: venueId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
