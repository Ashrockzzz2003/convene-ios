//
//  CabRequestMeta.swift
//  convene
//
//  Staff allotment meta shapes for transport — mirrors server staff-allotment-meta.ts.
//

import Foundation

struct SelfServeCabRequestMeta: Codable, Equatable {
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

struct TransportFleetMeta: Codable, Equatable {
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
struct RequestCabBody: Encodable, Equatable {
    let pickupLocation: TransportPickupLocation
    let expectedTimeOfArrival: String
    var mapsUrl: String?
    var notes: String?
    var forUserId: UUID?
}

/// Admin fleet assignment payload (transport ops meta on a task).
struct TransportFleetAssignment: Equatable {
    var requestedBy: String
    var regNo: String
    var driverName: String
    var driverContact: String
    var carModel: String
    var carType: TransportCarType
    var expectedTimeOfArrival: String
    var pickupLocation: TransportPickupLocation
    var mapsUrl: String?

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
