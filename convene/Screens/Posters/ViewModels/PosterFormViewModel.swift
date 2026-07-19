//
//  PosterFormViewModel.swift
//  convene
//
//  Shared form model for creating a new poster or editing an existing one.
//

import Foundation
import Observation

@Observable
@MainActor
final class PosterFormViewModel {
    enum Mode: Equatable {
        case create
        case edit(Poster)

        var isEditing: Bool {
            if case .edit = self { return true }
            return false
        }
    }

    let mode: Mode

    var title = ""
    var details = ""
    var posterType: PosterType = .banner
    var selectedVenue: PosterVenueRef?
    var selectedEvent: PosterEventRef?
    var assignedDesigner = ""
    var hasDueDate = false
    var dueDate: Date = .now.addingTimeInterval(86_400)

    var venues: [PosterVenueRef] = []
    var events: [PosterEventRef] = []
    var isLoadingOptions = false
    var isSaving = false
    var errorMessage: String?

    init(mode: Mode = .create) {
        self.mode = mode
        if case .edit(let poster) = mode {
            title = poster.title
            details = poster.details ?? ""
            posterType = poster.posterType
            selectedVenue = poster.venue
            selectedEvent = poster.event
            assignedDesigner = poster.assignedDesigner ?? ""
            hasDueDate = poster.dueDate != nil
            if let due = poster.dueDate {
                dueDate = due
            }
        }
    }

    var navigationTitle: String {
        mode.isEditing ? "Edit Request" : "New PR Request"
    }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && selectedVenue != nil
            && !isSaving
    }

    func loadOptions(using service: PosterService) async {
        isLoadingOptions = true
        defer { isLoadingOptions = false }

        do {
            venues = try await service.fetchVenueRefs()
            if selectedVenue == nil {
                selectedVenue = venues.first
            }
            await reloadEvents(using: service)
        } catch {
            errorMessage = "Couldn't load venues. Close and try again."
        }
    }

    func reloadEvents(using service: PosterService) async {
        guard let venue = selectedVenue else {
            events = []
            selectedEvent = nil
            return
        }

        do {
            events = try await service.fetchEventRefs(venueId: venue.id)
        } catch {
            events = []
        }
        if let selectedEvent, !events.contains(where: { $0.id == selectedEvent.id }) {
            self.selectedEvent = nil
        }
    }

    /// Saves the draft. Returns true on success so the sheet can dismiss.
    func save(using service: PosterService, actorName: String) async -> Bool {
        guard let venue = selectedVenue else { return false }

        isSaving = true
        errorMessage = nil
        defer { isSaving = false }

        let draft = PosterDraft(
            title: title,
            details: details,
            posterType: posterType,
            venueId: venue.id,
            eventId: selectedEvent?.id,
            assignedDesigner: assignedDesigner,
            dueDate: hasDueDate ? dueDate : nil
        )

        do {
            switch mode {
            case .create:
                try await service.createPoster(draft, requestedBy: actorName)
            case .edit(let poster):
                try await service.updatePoster(id: poster.id, draft: draft, editorName: actorName)
            }
            return true
        } catch {
            errorMessage = (error as? PosterServiceError)?.errorDescription
                ?? "Couldn't save the poster. Try again."
            return false
        }
    }
}
