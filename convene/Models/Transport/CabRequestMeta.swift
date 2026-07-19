//
//  CabRequestMeta.swift
//  convene
//
//  Staff allotment meta shapes for transport — mirrors server staff-allotment-meta.ts.
//

import Foundation

nonisolated struct SelfServeCabRequestMeta: Codable, Equatable, Sendable {
    let kind: String
    let requesterUserId: UUID
    let pickupLocation: TransportPickupLocation
    /// ISO 8601 expected pickup / arrival.
    let expectedTimeOfArrival: String
    var mapsUrl: String?
    var notes: String?

    init(
        requesterUserId: UUID,
        pickupLocation: TransportPickupLocation,
        expectedTimeOfArrival: String,
        mapsUrl: String? = nil,
        notes: String? = nil
    ) {
        self.kind = SelfServeCabRequestKind.value
        self.requesterUserId = requesterUserId
        self.pickupLocation = pickupLocation
        self.expectedTimeOfArrival = expectedTimeOfArrival
        self.mapsUrl = mapsUrl
        self.notes = notes
    }
}

nonisolated struct TransportFleetMeta: Codable, Equatable, Sendable {
    var requestedBy: String
    var regNo: String
    var driverName: String
    var driverContact: String
    var carModel: String
    var carType: TransportCarType
    var expectedTimeOfArrival: String
    var pickupLocation: TransportPickupLocation
    var mapsUrl: String?
}

/// POST /user-requests/cab body.
nonisolated struct RequestCabBody: Encodable, Equatable, Sendable {
    let pickupLocation: TransportPickupLocation
    let expectedTimeOfArrival: String
    var mapsUrl: String?
    var notes: String?
    var forUserId: UUID?
}

/// POST /tasks/transport body — admin creates a cab task and records the
/// fleet vehicle in one step (walk-in / phone requests).
nonisolated struct CreateAndAllotCabBody: Equatable, Sendable {
    var guestName: String
    var notes: String?
    var assignment: TransportFleetAssignment
}

/// Admin fleet assignment payload (transport ops meta on a task).
nonisolated struct TransportFleetAssignment: Equatable, Sendable {
    var requestedBy: String
    var regNo: String
    var driverName: String
    var driverContact: String
    var carModel: String
    var carType: TransportCarType
    var expectedTimeOfArrival: String
    var pickupLocation: TransportPickupLocation
    var mapsUrl: String?

    /// All mandatory fleet fields captured.
    var isComplete: Bool {
        ![requestedBy, regNo, driverName, driverContact, carModel]
            .contains { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    var asFleetMeta: TransportFleetMeta {
        TransportFleetMeta(
            requestedBy: requestedBy,
            regNo: regNo,
            driverName: driverName,
            driverContact: driverContact,
            carModel: carModel,
            carType: carType,
            expectedTimeOfArrival: expectedTimeOfArrival,
            pickupLocation: pickupLocation,
            mapsUrl: mapsUrl
        )
    }
}
