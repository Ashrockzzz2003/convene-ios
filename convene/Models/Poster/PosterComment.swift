//
//  PosterComment.swift
//  convene
//
//  Review comments pinned to a specific poster version.
//

import Foundation

struct PosterComment: Identifiable, Equatable, Hashable, Codable {
    let id: UUID
    let posterId: UUID
    /// Poster version the comment was written against (1-based).
    let version: Int
    let authorName: String
    let message: String
    let createdAt: Date

    init(
        id: UUID = UUID(),
        posterId: UUID,
        version: Int,
        authorName: String,
        message: String,
        createdAt: Date = .now
    ) {
        self.id = id
        self.posterId = posterId
        self.version = version
        self.authorName = authorName
        self.message = message
        self.createdAt = createdAt
    }
}
