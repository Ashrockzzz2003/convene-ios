//
//  RequestCabViewModel.swift
//  convene
//

import Observation
import SwiftUI

@Observable
@MainActor
final class RequestCabViewModel {
    var pickupLocation: TransportPickupLocation?
    var expectedTimeOfArrival = Date().addingTimeInterval(3_600)
    var mapsUrl = ""
    var notes = ""
    var existingRequest: CabUserRequest?
    var isLoadingList = false
    var isSubmitting = false
    var successMessage: String?
    var errorMessage: String?

    private let isoFormatter = ISO8601DateFormatter()

    var showForm: Bool {
        !isLoadingList && existingRequest == nil
    }

    var canSubmit: Bool {
        pickupLocation != nil && !isSubmitting
    }

    func loadExisting(using service: CabService, requesterUserId: UUID) async {
        isLoadingList = true
        errorMessage = nil
        defer { isLoadingList = false }

        do {
            let requests = try await service.fetchMyCabRequests(requesterUserId: requesterUserId)
            existingRequest = requests.first
        } catch {
            errorMessage = "Couldn't load your cab request."
        }
    }

    func submit(using service: CabService, requesterUserId: UUID) async {
        guard let pickupLocation else { return }

        isSubmitting = true
        successMessage = nil
        errorMessage = nil
        defer { isSubmitting = false }

        var body = RequestCabBody(
            pickupLocation: pickupLocation,
            expectedTimeOfArrival: isoFormatter.string(from: expectedTimeOfArrival)
        )
        let trimmedMaps = mapsUrl.trimmed
        if !trimmedMaps.isEmpty { body.mapsUrl = trimmedMaps }
        let trimmedNotes = notes.trimmed
        if !trimmedNotes.isEmpty { body.notes = trimmedNotes }

        do {
            try await service.submitCabRequest(body, requesterUserId: requesterUserId)
            successMessage = "Cab request submitted."
            await loadExisting(using: service, requesterUserId: requesterUserId)
            if existingRequest == nil {
                resetForm()
            }
        } catch let error as CabServiceError {
            errorMessage = error.errorDescription
            await loadExisting(using: service, requesterUserId: requesterUserId)
        } catch {
            errorMessage = "Couldn't submit your request. Please try again."
        }
    }

    private func resetForm() {
        pickupLocation = nil
        expectedTimeOfArrival = Date().addingTimeInterval(3_600)
        mapsUrl = ""
        notes = ""
    }
}
