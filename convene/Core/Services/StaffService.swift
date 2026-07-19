//
//  StaffService.swift
//  convene
//

import Foundation

protocol StaffService: Sendable {
    func listMembers(query: String?, category: StaffCategory?) async throws -> [StaffMember]
    func member(id: UUID) async throws -> StaffMember
    func saveMember(_ member: StaffMember) async throws
    func deleteMember(id: UUID) async throws
    func assignments(for target: StaffAssignmentTarget) async throws -> [StaffAssignment]
    func saveAssignment(_ assignment: StaffAssignment) async throws
    func deleteAssignment(id: UUID) async throws
}

enum StaffServiceError: LocalizedError {
    case notFound
    case duplicateEmail

    var errorDescription: String? {
        switch self {
        case .notFound: "That staff record could not be found."
        case .duplicateEmail: "A staff member with this email already exists."
        }
    }
}

actor MockStaffService: StaffService {
    private var members: [StaffMember]
    private var storedAssignments: [StaffAssignment]

    init(
        members: [StaffMember]? = nil,
        assignments: [StaffAssignment]? = nil
    ) {
        self.members = members ?? Self.seedMembers
        self.storedAssignments = assignments ?? Self.seedAssignments
    }

    func listMembers(query: String?, category: StaffCategory?) async throws -> [StaffMember] {
        try await delay()
        let normalized = query?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() ?? ""
        return members
            .filter { category == nil || $0.category == category }
            .filter {
                normalized.isEmpty
                    || $0.name.lowercased().contains(normalized)
                    || $0.email.lowercased().contains(normalized)
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    func member(id: UUID) async throws -> StaffMember {
        try await delay()
        guard let member = members.first(where: { $0.id == id }) else {
            throw StaffServiceError.notFound
        }
        return member
    }

    func saveMember(_ member: StaffMember) async throws {
        try await delay()
        guard !members.contains(where: {
            $0.id != member.id
                && $0.email.caseInsensitiveCompare(member.email) == .orderedSame
        }) else {
            throw StaffServiceError.duplicateEmail
        }

        if let index = members.firstIndex(where: { $0.id == member.id }) {
            members[index] = member
        } else {
            members.append(member)
        }
    }

    func deleteMember(id: UUID) async throws {
        try await delay()
        guard members.contains(where: { $0.id == id }) else {
            throw StaffServiceError.notFound
        }
        members.removeAll { $0.id == id }
        storedAssignments.removeAll { $0.staffID == id }
    }

    func assignments(for target: StaffAssignmentTarget) async throws -> [StaffAssignment] {
        try await delay()
        return storedAssignments.filter { $0.target == target }
    }

    func saveAssignment(_ assignment: StaffAssignment) async throws {
        try await delay()
        guard members.contains(where: { $0.id == assignment.staffID }) else {
            throw StaffServiceError.notFound
        }
        if let index = storedAssignments.firstIndex(where: { $0.id == assignment.id }) {
            storedAssignments[index] = assignment
        } else {
            storedAssignments.append(assignment)
        }
    }

    func deleteAssignment(id: UUID) async throws {
        try await delay()
        guard storedAssignments.contains(where: { $0.id == id }) else {
            throw StaffServiceError.notFound
        }
        storedAssignments.removeAll { $0.id == id }
    }

    private func delay() async throws {
        try await Task.sleep(for: .milliseconds(180))
    }

    private nonisolated static let seedMembers: [StaffMember] = [
        StaffMember(
            id: UUID(uuidString: "51100001-0000-4000-8000-000000000001")!,
            name: "Meera S.",
            email: "meera@amrita.edu",
            phone: "+91 90000 00001",
            category: .collegeStaff,
            verticals: [.hall, .pr]
        ),
        StaffMember(
            id: UUID(uuidString: "51100002-0000-4000-8000-000000000002")!,
            name: "Ravi K.",
            email: "ravi@student.amrita.edu",
            phone: "+91 90000 00002",
            category: .student,
            verticals: [.hall, .transport]
        ),
        StaffMember(
            id: UUID(uuidString: "51100003-0000-4000-8000-000000000003")!,
            name: "Anita Joseph",
            email: "anita@vendor.example",
            category: .other,
            verticals: [.food]
        ),
    ]

    private nonisolated static let seedAssignments: [StaffAssignment] = [
        StaffAssignment(
            id: UUID(uuidString: "51200001-0000-4000-8000-000000000001")!,
            staffID: UUID(uuidString: "51100001-0000-4000-8000-000000000001")!,
            target: .venue(UUID(uuidString: "A1000001-0000-4000-8000-000000000001")!),
            role: "Venue lead",
            status: .ongoing
        ),
        StaffAssignment(
            id: UUID(uuidString: "51200002-0000-4000-8000-000000000002")!,
            staffID: UUID(uuidString: "51100002-0000-4000-8000-000000000002")!,
            target: .venue(UUID(uuidString: "A1000001-0000-4000-8000-000000000001")!),
            role: "Stage crew",
            status: .upcoming
        ),
    ]
}
