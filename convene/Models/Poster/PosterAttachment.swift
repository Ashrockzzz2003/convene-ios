//
//  PosterAttachment.swift
//  convene
//
//  Attachment/preview metadata for a poster version. Mock-backed, so the
//  preview is described by a symbol + tint rather than real image data.
//

import Foundation

enum PosterAttachmentKind: String, Codable, CaseIterable, Identifiable, Hashable {
    case image = "IMAGE"
    case pdf = "PDF"
    case vector = "VECTOR"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .image: "Image"
        case .pdf: "PDF"
        case .vector: "Vector"
        }
    }

    var systemImage: String {
        switch self {
        case .image: "photo.fill"
        case .pdf: "doc.richtext.fill"
        case .vector: "square.on.circle.fill"
        }
    }
}

struct PosterAttachment: Identifiable, Equatable, Hashable, Codable {
    let id: UUID
    let fileName: String
    let kind: PosterAttachmentKind
    let fileSizeBytes: Int
    let pixelWidth: Int?
    let pixelHeight: Int?
    /// Poster version this file belongs to (1-based).
    let version: Int
    let uploadedBy: String
    let uploadedAt: Date

    init(
        id: UUID = UUID(),
        fileName: String,
        kind: PosterAttachmentKind = .image,
        fileSizeBytes: Int = 0,
        pixelWidth: Int? = nil,
        pixelHeight: Int? = nil,
        version: Int = 1,
        uploadedBy: String,
        uploadedAt: Date = .now
    ) {
        self.id = id
        self.fileName = fileName
        self.kind = kind
        self.fileSizeBytes = fileSizeBytes
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.version = version
        self.uploadedBy = uploadedBy
        self.uploadedAt = uploadedAt
    }

    var formattedFileSize: String {
        ByteCountFormatter.string(fromByteCount: Int64(fileSizeBytes), countStyle: .file)
    }

    var formattedDimensions: String? {
        guard let pixelWidth, let pixelHeight else { return nil }
        return "\(pixelWidth) × \(pixelHeight) px"
    }
}
