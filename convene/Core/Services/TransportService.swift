//
//  TransportService.swift
//  convene
//
//  Transport API surface — cab requests, fleet allotment, lifecycle
//  mutations, and notifications. `CabService` remains as a compatibility
//  alias in CabService.swift.
//

import Foundation

protocol TransportService: Sendable {
    // Requester
    func fetchMyCabRequests(requesterUserId: UUID) async throws -> [CabUserRequest]
    func submitCabRequest(_ body: RequestCabBody, requesterUserId: UUID) async throws

    // Admin
    func fetchTransportTasks() async throws -> [StaffAllotmentTask]
    func fetchTransportTask(id: UUID) async throws -> StaffAllotmentTask
    func assignFleet(taskId: UUID, assignment: TransportFleetAssignment) async throws
    func createAndAllotCab(_ body: CreateAndAllotCabBody) async throws

    // Lifecycle
    func cancelRequest(taskId: UUID, reason: String?) async throws
    func completeRequest(taskId: UUID) async throws

    // Notifications
    func fetchNotifications(taskId: UUID) async throws -> [TransportNotification]
    func sendNotification(_ body: SendTransportNotificationBody) async throws
}

enum TransportServiceError: LocalizedError {
    case duplicateRequest
    case notFound
    case invalidTransition(from: TransportRequestStatus)

    var errorDescription: String? {
        switch self {
        case .duplicateRequest:
            "A cab request already exists for this user. Only one cab request is allowed per guest."
        case .notFound:
            "That cab request could not be found."
        case .invalidTransition(let from):
            "This action isn't available for a \(from.displayName.lowercased()) request."
        }
    }
}

actor MockTransportService: TransportService {
    private var tasks: [StaffAllotmentTask]
    private var notifications: [TransportNotification]

    init() {
        tasks = Self.seedTasks()
        notifications = Self.seedNotifications()
    }

    // MARK: - Requester

    func fetchMyCabRequests(requesterUserId: UUID) async throws -> [CabUserRequest] {
        try await delay()
        return tasks
            .filter { $0.selfServeMeta?.requesterUserId == requesterUserId }
            .sorted { $0.createdAt > $1.createdAt }
            .map { Self.cabUserRequest(from: $0) }
    }

    func submitCabRequest(_ body: RequestCabBody, requesterUserId: UUID) async throws {
        try await delay(.milliseconds(500))
        let hasActive = tasks.contains {
            $0.selfServeMeta?.requesterUserId == requesterUserId && $0.transportStatus.isActive
        }
        if hasActive {
            throw TransportServiceError.duplicateRequest
        }

        let meta = SelfServeCabRequestMeta(
            requesterUserId: requesterUserId,
            pickupLocation: body.pickupLocation,
            expectedTimeOfArrival: body.expectedTimeOfArrival,
            mapsUrl: body.mapsUrl,
            notes: body.notes
        )
        let eta = ISO8601DateFormatter().date(from: body.expectedTimeOfArrival)
        tasks.append(
            StaffAllotmentTask(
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
                updatedAt: .now,
                transportStatus: .new
            )
        )
    }

    // MARK: - Admin

    func fetchTransportTasks() async throws -> [StaffAllotmentTask] {
        try await delay()
        return tasks
            .filter { $0.vertical == .transport }
            .sorted { ($0.startTime ?? .distantFuture) < ($1.startTime ?? .distantFuture) }
    }

    func fetchTransportTask(id: UUID) async throws -> StaffAllotmentTask {
        try await delay(.milliseconds(180))
        guard let task = tasks.first(where: { $0.id == id }) else {
            throw TransportServiceError.notFound
        }
        return task
    }

    func assignFleet(taskId: UUID, assignment: TransportFleetAssignment) async throws {
        try await delay()
        let index = try index(of: taskId)
        guard tasks[index].transportStatus.isActive else {
            throw TransportServiceError.invalidTransition(from: tasks[index].transportStatus)
        }
        tasks[index].fleetMeta = assignment.asFleetMeta
        tasks[index].status = .ongoing
        tasks[index].transportStatus = .allotted
        tasks[index].statusUpdatesSummary = "Cab \(assignment.regNo) allotted"
        tasks[index].updatedAt = .now
    }

    func createAndAllotCab(_ body: CreateAndAllotCabBody) async throws {
        try await delay(.milliseconds(500))
        let eta = ISO8601DateFormatter().date(from: body.assignment.expectedTimeOfArrival)
        tasks.append(
            StaffAllotmentTask(
                id: UUID(),
                title: "Cab request — \(body.guestName)",
                desc: body.notes,
                statusUpdatesSummary: "Cab \(body.assignment.regNo) allotted",
                vertical: .transport,
                isOffline: true,
                startTime: eta,
                endTime: nil,
                selfServeMeta: nil,
                fleetMeta: body.assignment.asFleetMeta,
                status: .ongoing,
                assigneeUserId: nil,
                createdAt: .now,
                updatedAt: .now,
                transportStatus: .allotted
            )
        )
    }

    // MARK: - Lifecycle

    func cancelRequest(taskId: UUID, reason: String?) async throws {
        try await delay()
        let index = try index(of: taskId)
        guard tasks[index].transportStatus.isActive else {
            throw TransportServiceError.invalidTransition(from: tasks[index].transportStatus)
        }
        tasks[index].transportStatus = .cancelled
        tasks[index].cancellationReason = reason?.trimmingCharacters(in: .whitespacesAndNewlines)
        tasks[index].status = .completed
        tasks[index].statusUpdatesSummary = "Request cancelled"
        tasks[index].updatedAt = .now
    }

    func completeRequest(taskId: UUID) async throws {
        try await delay()
        let index = try index(of: taskId)
        guard tasks[index].transportStatus == .allotted else {
            throw TransportServiceError.invalidTransition(from: tasks[index].transportStatus)
        }
        tasks[index].transportStatus = .done
        tasks[index].status = .completed
        tasks[index].statusUpdatesSummary = "Trip completed"
        tasks[index].updatedAt = .now
    }

    // MARK: - Notifications

    func fetchNotifications(taskId: UUID) async throws -> [TransportNotification] {
        try await delay(.milliseconds(180))
        return notifications
            .filter { $0.taskId == taskId }
            .sorted { $0.sentAt > $1.sentAt }
    }

    func sendNotification(_ body: SendTransportNotificationBody) async throws {
        try await delay()
        guard tasks.contains(where: { $0.id == body.taskId }) else {
            throw TransportServiceError.notFound
        }
        notifications.append(
            TransportNotification(
                id: UUID(),
                taskId: body.taskId,
                audience: body.audience,
                message: body.message.trimmingCharacters(in: .whitespacesAndNewlines),
                sentBy: "Transport desk",
                sentAt: .now
            )
        )
    }

    // MARK: - Helpers

    private func index(of taskId: UUID) throws -> Int {
        guard let index = tasks.firstIndex(where: { $0.id == taskId }) else {
            throw TransportServiceError.notFound
        }
        return index
    }

    private func delay(_ duration: Duration = .milliseconds(400)) async throws {
        try await Task.sleep(for: duration)
    }

    private nonisolated static func cabUserRequest(from task: StaffAllotmentTask) -> CabUserRequest {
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

    // MARK: - Seeds (stable UUIDs)

    /// Public seed for SwiftUI previews (first frame, no await).
    nonisolated static func previewTasks() -> [StaffAllotmentTask] { seedTasks() }

    private nonisolated static func seedTasks() -> [StaffAllotmentTask] {
        let requesterA = UUID(uuidString: "B1000001-0000-4000-8000-000000000001")!
        let requesterB = UUID(uuidString: "B1000002-0000-4000-8000-000000000002")!
        let requesterC = UUID(uuidString: "B1000003-0000-4000-8000-000000000003")!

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
                updatedAt: .now.addingTimeInterval(-3_600),
                transportStatus: .new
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
                updatedAt: .now.addingTimeInterval(-1_800),
                transportStatus: .allotted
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
                updatedAt: .now.addingTimeInterval(-8_600),
                transportStatus: .new
            ),
            StaffAllotmentTask(
                id: UUID(uuidString: "C1000004-0000-4000-8000-000000000004")!,
                title: "Cab request — Prof. Iyer",
                desc: "Keynote speaker drop-off",
                statusUpdatesSummary: "Trip completed",
                vertical: .transport,
                isOffline: true,
                startTime: .now.addingTimeInterval(-14_400),
                endTime: .now.addingTimeInterval(-10_800),
                selfServeMeta: nil,
                fleetMeta: TransportFleetMeta(
                    requestedBy: "Speaker liaison",
                    regNo: "TN 37 CD 5678",
                    driverName: "Selvam",
                    driverContact: "+91 90876 54321",
                    carModel: "Etios",
                    carType: .redTaxi,
                    expectedTimeOfArrival: ISO8601DateFormatter().string(from: .now.addingTimeInterval(-14_400)),
                    pickupLocation: .airport
                ),
                status: .completed,
                assigneeUserId: nil,
                createdAt: .now.addingTimeInterval(-86_400),
                updatedAt: .now.addingTimeInterval(-10_800),
                transportStatus: .done
            ),
            StaffAllotmentTask(
                id: UUID(uuidString: "C1000005-0000-4000-8000-000000000005")!,
                title: "Cab request — Anita D.",
                desc: nil,
                statusUpdatesSummary: "Request cancelled",
                vertical: .transport,
                isOffline: true,
                startTime: .now.addingTimeInterval(10_800),
                endTime: nil,
                selfServeMeta: SelfServeCabRequestMeta(
                    requesterUserId: requesterC,
                    pickupLocation: .railwayStation,
                    expectedTimeOfArrival: ISO8601DateFormatter().string(from: .now.addingTimeInterval(10_800)),
                    notes: "Arriving on the Kovai Express"
                ),
                fleetMeta: nil,
                status: .completed,
                assigneeUserId: nil,
                createdAt: .now.addingTimeInterval(-21_600),
                updatedAt: .now.addingTimeInterval(-4_200),
                transportStatus: .cancelled,
                cancellationReason: "Guest rescheduled travel to next week"
            ),
        ]
    }

    private nonisolated static func seedNotifications() -> [TransportNotification] {
        [
            TransportNotification(
                id: UUID(uuidString: "D1000001-0000-4000-8000-000000000001")!,
                taskId: UUID(uuidString: "C1000002-0000-4000-8000-000000000002")!,
                audience: .endUser,
                message: "Your cab TN 09 AB 1234 (Kumar) is on the way to the railway station.",
                sentBy: "Transport desk",
                sentAt: .now.addingTimeInterval(-1_800)
            ),
            TransportNotification(
                id: UUID(uuidString: "D1000002-0000-4000-8000-000000000002")!,
                taskId: UUID(uuidString: "C1000004-0000-4000-8000-000000000004")!,
                audience: .involved,
                message: "Prof. Iyer dropped at the venue. Trip closed.",
                sentBy: "Transport desk",
                sentAt: .now.addingTimeInterval(-10_800)
            ),
        ]
    }
}
