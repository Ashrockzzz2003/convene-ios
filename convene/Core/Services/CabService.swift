//
//  CabService.swift
//  convene
//

import Foundation

protocol CabService: Sendable {
    func fetchMyCabRequests(requesterUserId: UUID) async throws -> [CabUserRequest]
    func fetchTransportTasks() async throws -> [StaffAllotmentTask]
    func submitCabRequest(_ body: RequestCabBody, requesterUserId: UUID) async throws
    func assignFleet(taskId: UUID, assignment: TransportFleetAssignment) async throws
}

struct MockCabService: CabService {
    private static var tasks: [StaffAllotmentTask] = MockCabService.seedTasks()

    func fetchMyCabRequests(requesterUserId: UUID) async throws -> [CabUserRequest] {
        try await Task.sleep(for: .milliseconds(400))
        return Self.tasks
            .filter { $0.selfServeMeta?.requesterUserId == requesterUserId }
            .map { Self.cabUserRequest(from: $0) }
    }

    func fetchTransportTasks() async throws -> [StaffAllotmentTask] {
        try await Task.sleep(for: .milliseconds(400))
        return Self.tasks
            .filter { $0.vertical == .transport }
            .sorted { ($0.startTime ?? .distantFuture) < ($1.startTime ?? .distantFuture) }
    }

    func submitCabRequest(_ body: RequestCabBody, requesterUserId: UUID) async throws {
        try await Task.sleep(for: .milliseconds(500))
        if Self.tasks.contains(where: { $0.selfServeMeta?.requesterUserId == requesterUserId }) {
            throw CabServiceError.duplicateRequest
        }

        let meta = SelfServeCabRequestMeta(
            requesterUserId: requesterUserId,
            pickupLocation: body.pickupLocation,
            expectedTimeOfArrival: body.expectedTimeOfArrival,
            mapsUrl: body.mapsUrl,
            notes: body.notes
        )
        let eta = ISO8601DateFormatter().date(from: body.expectedTimeOfArrival)
        let task = StaffAllotmentTask(
            id: UUID(),
            title: "Cab request — Guest",
            desc: body.notes,
            statusUpdatesSummary: "No status update yet",
            vertical: .transport,
            isOffline: true,
            startTime: eta,
            endTime: nil,
            selfServeMeta: meta,
            fleetMeta: nil,
            status: .upcoming,
            assigneeUserId: nil,
            createdAt: .now,
            updatedAt: .now
        )
        Self.tasks.append(task)
    }

    func assignFleet(taskId: UUID, assignment: TransportFleetAssignment) async throws {
        try await Task.sleep(for: .milliseconds(400))
        guard let index = Self.tasks.firstIndex(where: { $0.id == taskId }) else { return }
        let existing = Self.tasks[index]
        Self.tasks[index] = StaffAllotmentTask(
            id: existing.id,
            title: existing.title,
            desc: existing.desc,
            statusUpdatesSummary: existing.statusUpdatesSummary,
            vertical: existing.vertical,
            isOffline: existing.isOffline,
            startTime: existing.startTime,
            endTime: existing.endTime,
            selfServeMeta: existing.selfServeMeta,
            fleetMeta: assignment.asFleetMeta,
            status: .ongoing,
            assigneeUserId: existing.assigneeUserId,
            createdAt: existing.createdAt,
            updatedAt: .now
        )
    }

    private static func cabUserRequest(from task: StaffAllotmentTask) -> CabUserRequest {
        let expectedIso = task.selfServeMeta?.expectedTimeOfArrival
            ?? task.fleetMeta?.expectedTimeOfArrival
            ?? task.startTime.map { ISO8601DateFormatter().string(from: $0) }
        let expectedAt = expectedIso.flatMap { ISO8601DateFormatter().date(from: $0) }
        let isPast = expectedAt.map { $0 < .now } ?? false
        let fleetAssigned = TransportMeta.isFleetRecorded(in: task.fleetMeta)
        return CabUserRequest(
            task: task,
            pickupAssigned: task.assigneeUserId != nil || fleetAssigned,
            assigneeUserId: task.assigneeUserId,
            expectedPickupAt: expectedAt,
            isExpectedPickupTimePast: isPast
        )
    }

    private static func seedTasks() -> [StaffAllotmentTask] {
        let requesterA = UUID(uuidString: "B1000001-0000-4000-8000-000000000001")!
        let requesterB = UUID(uuidString: "B1000002-0000-4000-8000-000000000002")!

        return [
            StaffAllotmentTask(
                id: UUID(uuidString: "C1000001-0000-4000-8000-000000000001")!,
                title: "Cab request — Meera S.",
                desc: "VIP guest — placard at arrivals",
                statusUpdatesSummary: "No status update yet",
                vertical: .transport,
                isOffline: true,
                startTime: .now.addingTimeInterval(3_600),
                endTime: nil,
                selfServeMeta: SelfServeCabRequestMeta(
                    requesterUserId: requesterA,
                    pickupLocation: .airport,
                    expectedTimeOfArrival: ISO8601DateFormatter().string(from: .now.addingTimeInterval(3_600)),
                    notes: "VIP guest — placard at arrivals"
                ),
                fleetMeta: nil,
                status: .upcoming,
                assigneeUserId: nil,
                createdAt: .now.addingTimeInterval(-3_600),
                updatedAt: .now.addingTimeInterval(-3_600)
            ),
            StaffAllotmentTask(
                id: UUID(uuidString: "C1000002-0000-4000-8000-000000000002")!,
                title: "Cab request — Ravi K.",
                desc: nil,
                statusUpdatesSummary: "Driver en route",
                vertical: .transport,
                isOffline: true,
                startTime: .now.addingTimeInterval(7_200),
                endTime: nil,
                selfServeMeta: nil,
                fleetMeta: TransportFleetMeta(
                    requestedBy: "Transport desk",
                    regNo: "TN 09 AB 1234",
                    driverName: "Kumar",
                    driverContact: "+91 98765 43210",
                    carModel: "Innova",
                    carType: .amrita,
                    expectedTimeOfArrival: ISO8601DateFormatter().string(from: .now.addingTimeInterval(7_200)),
                    pickupLocation: .railwayStation
                ),
                status: .ongoing,
                assigneeUserId: nil,
                createdAt: .now.addingTimeInterval(-7_200),
                updatedAt: .now.addingTimeInterval(-1_800)
            ),
            StaffAllotmentTask(
                id: UUID(uuidString: "C1000003-0000-4000-8000-000000000003")!,
                title: "Cab request — Comms Team",
                desc: "Press kit in boot",
                statusUpdatesSummary: "No status update yet",
                vertical: .transport,
                isOffline: true,
                startTime: .now.addingTimeInterval(-1_800),
                endTime: nil,
                selfServeMeta: SelfServeCabRequestMeta(
                    requesterUserId: requesterB,
                    pickupLocation: .googleMapsURL,
                    expectedTimeOfArrival: ISO8601DateFormatter().string(from: .now.addingTimeInterval(-1_800)),
                    mapsUrl: "https://maps.google.com/?q=Media+Center",
                    notes: "Press kit in boot"
                ),
                fleetMeta: nil,
                status: .upcoming,
                assigneeUserId: nil,
                createdAt: .now.addingTimeInterval(-8_600),
                updatedAt: .now.addingTimeInterval(-8_600)
            ),
        ]
    }
}

enum CabServiceError: LocalizedError {
    case duplicateRequest

    var errorDescription: String? {
        switch self {
        case .duplicateRequest:
            "A cab request already exists for this user. Only one cab request is allowed per guest."
        }
    }
}
