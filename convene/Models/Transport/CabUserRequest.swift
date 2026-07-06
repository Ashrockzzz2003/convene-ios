//
//  CabUserRequest.swift
//  convene
//
//  GET /user-requests/my cab rows and staff allotment task shape.
//

import Foundation
import SwiftUI

/// Task row from GET /tasks (subset used by transport).
struct StaffAllotmentTask: Identifiable, Equatable {
    let id: UUID
    let title: String
    let desc: String?
    let statusUpdatesSummary: String
    let vertical: Vertical
    let isOffline: Bool
    let startTime: Date?
    let endTime: Date?
    let selfServeMeta: SelfServeCabRequestMeta?
    let fleetMeta: TransportFleetMeta?
    let status: StaffAllotmentStatus?
    let assigneeUserId: UUID?
    let createdAt: Date
    let updatedAt: Date
}

/// GET /user-requests/my — task plus cab-specific fields.
struct CabUserRequest: Identifiable, Equatable {
    let task: StaffAllotmentTask
    let pickupAssigned: Bool
    let assigneeUserId: UUID?
    let expectedPickupAt: Date?
    let isExpectedPickupTimePast: Bool

    var id: UUID { task.id }

    var isCabArranged: Bool {
        pickupAssigned || TransportMeta.isFleetRecorded(in: task.fleetMeta)
    }

    var statusTint: Color {
        if isCabArranged { return .googleGreen }
        if isExpectedPickupTimePast { return .googleYellow }
        return .conveneAccent
    }

    var statusLabel: String {
        if isCabArranged { return "Cab arranged" }
        if isExpectedPickupTimePast { return "Pickup time passed" }
        return "Awaiting assignment"
    }
}

enum TransportMeta {
    static func isFleetRecorded(in meta: TransportFleetMeta?) -> Bool {
        guard let meta else { return false }
        let eta = ISO8601DateFormatter().date(from: meta.expectedTimeOfArrival)
        return !meta.requestedBy.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !meta.regNo.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !meta.driverName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !meta.driverContact.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !meta.carModel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && eta != nil
    }

    static func pickupLabel(for location: TransportPickupLocation) -> String {
        location.displayName
    }

    static func pickupLabel(for task: StaffAllotmentTask) -> String {
        if let meta = task.selfServeMeta {
            return meta.pickupLocation.displayName
        }
        if let meta = task.fleetMeta {
            return meta.pickupLocation.displayName
        }
        return "—"
    }

    static func fleetSummaryLines(for task: StaffAllotmentTask) -> [(label: String, value: String)] {
        guard let meta = task.fleetMeta, isFleetRecorded(in: meta) else { return [] }
        var lines: [(String, String)] = []
        let vehicle = [meta.regNo, meta.carModel].filter { !$0.isEmpty }.joined(separator: " · ")
        if !vehicle.isEmpty {
            lines.append(("Vehicle", vehicle))
        }
        let driver = [meta.driverName, meta.driverContact].filter { !$0.isEmpty }.joined(separator: " · ")
        if !driver.isEmpty {
            lines.append(("Driver", driver))
        }
        return lines
    }

    static func assignmentPrefill(from task: StaffAllotmentTask) -> TransportFleetAssignment {
        if let fleet = task.fleetMeta {
            return TransportFleetAssignment(
                requestedBy: fleet.requestedBy,
                regNo: fleet.regNo,
                driverName: fleet.driverName,
                driverContact: fleet.driverContact,
                carModel: fleet.carModel,
                carType: fleet.carType,
                expectedTimeOfArrival: fleet.expectedTimeOfArrival,
                pickupLocation: fleet.pickupLocation,
                mapsUrl: fleet.mapsUrl
            )
        }
        if let selfServe = task.selfServeMeta {
            return TransportFleetAssignment(
                requestedBy: "",
                regNo: "",
                driverName: "",
                driverContact: "",
                carModel: "",
                carType: .amrita,
                expectedTimeOfArrival: selfServe.expectedTimeOfArrival,
                pickupLocation: selfServe.pickupLocation,
                mapsUrl: selfServe.mapsUrl
            )
        }
        return TransportFleetAssignment(
            requestedBy: "",
            regNo: "",
            driverName: "",
            driverContact: "",
            carModel: "",
            carType: .amrita,
            expectedTimeOfArrival: ISO8601DateFormatter().string(from: .now),
            pickupLocation: .airport,
            mapsUrl: nil
        )
    }
}
