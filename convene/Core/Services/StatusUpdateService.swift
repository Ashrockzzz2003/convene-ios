//
//  StatusUpdateService.swift
//  convene
//

import Foundation

protocol StatusUpdateService: Sendable {
    func list(for target: StatusTarget) async throws -> [StatusUpdateEntry]
    func create(_ entry: StatusUpdateEntry) async throws
    func update(_ entry: StatusUpdateEntry) async throws
    func delete(id: UUID, target: StatusTarget) async throws
}

enum StatusUpdateServiceError: LocalizedError {
    case notFound
    case aiUpdateIsReadOnly

    var errorDescription: String? {
        switch self {
        case .notFound: "That status update could not be found."
        case .aiUpdateIsReadOnly: "AI-generated summaries cannot be edited manually."
        }
    }
}

actor MockStatusUpdateService: StatusUpdateService {
    private var entries: [StatusUpdateEntry]

    init(entries: [StatusUpdateEntry] = []) {
        self.entries = entries
    }

    func list(for target: StatusTarget) async throws -> [StatusUpdateEntry] {
        try await delay()
        return entries
            .filter { $0.target == target }
            .sorted { $0.createdAt > $1.createdAt }
    }

    func create(_ entry: StatusUpdateEntry) async throws {
        try await delay()
        entries.append(entry)
    }

    func update(_ entry: StatusUpdateEntry) async throws {
        try await delay()
        guard entry.source == .manual else {
            throw StatusUpdateServiceError.aiUpdateIsReadOnly
        }
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else {
            throw StatusUpdateServiceError.notFound
        }
        entries[index] = entry
    }

    func delete(id: UUID, target: StatusTarget) async throws {
        try await delay()
        guard let entry = entries.first(where: { $0.id == id && $0.target == target }) else {
            throw StatusUpdateServiceError.notFound
        }
        guard entry.source == .manual else {
            throw StatusUpdateServiceError.aiUpdateIsReadOnly
        }
        entries.removeAll { $0.id == id }
    }

    private func delay() async throws {
        try await Task.sleep(for: .milliseconds(160))
    }
}
