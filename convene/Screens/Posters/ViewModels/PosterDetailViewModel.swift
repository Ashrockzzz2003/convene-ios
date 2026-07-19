//
//  PosterDetailViewModel.swift
//  convene
//
//  Drives the poster detail screen: fresh fetch, review actions
//  (approve / reject / cancel / submit), comments, and timeline.
//

import Observation
import SwiftUI

@Observable
@MainActor
final class PosterDetailViewModel {
    var poster: Poster
    var comments: [PosterComment] = []
    var timeline: [PosterTimelineEntry] = []
    var isLoading = false
    var isPerformingAction = false
    var errorMessage: String?
    var commentDraft = ""

    /// Set when a review action or comment succeeds, so the list can refresh.
    private(set) var didMutate = false

    init(poster: Poster) {
        self.poster = poster
    }

    func load(using service: PosterService) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        async let posterTask = service.fetchPoster(id: poster.id)
        async let commentsTask = service.fetchComments(posterId: poster.id)
        async let timelineTask = service.fetchTimeline(posterId: poster.id)

        do {
            let (freshPoster, loadedComments, loadedTimeline) = try await (posterTask, commentsTask, timelineTask)
            poster = freshPoster
            comments = loadedComments
            timeline = loadedTimeline
        } catch {
            errorMessage = (error as? PosterServiceError)?.errorDescription
                ?? "Couldn't load this poster. Try again."
        }
    }

    func submitForReview(using service: PosterService, actorName: String) async {
        await perform {
            try await service.submitForReview(id: poster.id, actorName: actorName)
        } refreshTimelineUsing: { service }
    }

    func approve(using service: PosterService, reviewerName: String) async {
        await perform {
            try await service.approvePoster(id: poster.id, reviewerName: reviewerName)
        } refreshTimelineUsing: { service }
    }

    func reject(using service: PosterService, reason: String, reviewerName: String) async {
        await perform {
            try await service.rejectPoster(id: poster.id, reason: reason, reviewerName: reviewerName)
        } refreshTimelineUsing: { service }
    }

    func cancel(using service: PosterService, actorName: String) async {
        await perform {
            try await service.cancelPoster(id: poster.id, actorName: actorName)
        } refreshTimelineUsing: { service }
    }

    func addComment(using service: PosterService, authorName: String) async {
        let message = commentDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !message.isEmpty else { return }

        isPerformingAction = true
        errorMessage = nil
        defer { isPerformingAction = false }

        do {
            try await service.addComment(posterId: poster.id, message: message, authorName: authorName)
            commentDraft = ""
            didMutate = true
            comments = try await service.fetchComments(posterId: poster.id)
            timeline = try await service.fetchTimeline(posterId: poster.id)
        } catch {
            errorMessage = (error as? PosterServiceError)?.errorDescription
                ?? "Couldn't post the comment. Try again."
        }
    }

    private func perform(
        _ action: () async throws -> Poster,
        refreshTimelineUsing service: () -> PosterService
    ) async {
        isPerformingAction = true
        errorMessage = nil
        defer { isPerformingAction = false }

        do {
            poster = try await action()
            didMutate = true
            timeline = try await service().fetchTimeline(posterId: poster.id)
        } catch {
            errorMessage = (error as? PosterServiceError)?.errorDescription
                ?? "That action couldn't be completed. Try again."
        }
    }
}
