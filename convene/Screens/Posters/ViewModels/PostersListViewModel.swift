//
//  PostersListViewModel.swift
//  convene
//
//  Loads and filters the poster catalog for the Posters tab.
//

import Observation
import SwiftUI

@Observable
@MainActor
final class PostersListViewModel {
    var posters: [Poster] = []
    var venues: [PosterVenueRef] = []
    var isLoading = false
    var errorMessage: String?
    var hasLoadedOnce = false

    var searchText = ""
    var statusFilter: PosterStatus?
    var typeFilter: PosterType?
    var venueFilter: PosterVenueRef?

    var hasActiveFilters: Bool {
        statusFilter != nil || typeFilter != nil || venueFilter != nil
    }

    var filteredPosters: [Poster] {
        posters.filter { poster in
            if let statusFilter, poster.status != statusFilter { return false }
            if let typeFilter, poster.posterType != typeFilter { return false }
            if let venueFilter, poster.venue.id != venueFilter.id { return false }

            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return true }
            return poster.title.localizedCaseInsensitiveContains(query)
                || poster.venue.name.localizedCaseInsensitiveContains(query)
                || (poster.event?.name.localizedCaseInsensitiveContains(query) ?? false)
                || poster.posterType.displayName.localizedCaseInsensitiveContains(query)
        }
    }

    func load(using service: PosterService) async {
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            hasLoadedOnce = true
        }

        async let postersTask = service.fetchPosters()
        async let venuesTask = service.fetchVenueRefs()

        do {
            let (loadedPosters, loadedVenues) = try await (postersTask, venuesTask)
            posters = loadedPosters
            venues = loadedVenues
        } catch {
            errorMessage = "Couldn't load posters. Pull to refresh and try again."
        }
    }

    /// Reload without flipping into the full-screen loading state — used when
    /// returning from detail or after a sheet saves.
    func refreshQuietly(using service: PosterService) async {
        do {
            posters = try await service.fetchPosters()
        } catch {
            // Keep showing the last good list on background refresh failure.
        }
    }

    func clearFilters() {
        statusFilter = nil
        typeFilter = nil
        venueFilter = nil
    }
}
