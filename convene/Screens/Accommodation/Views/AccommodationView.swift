//
//  AccommodationView.swift
//  convene
//

import SwiftUI

@MainActor
struct AccommodationView: View {
    @State private var viewModel: AccommodationViewModel
    @State private var searchText = ""
    @State private var statusFilter: AccommodationPoolStatus?
    @State private var showsRequestSheet = false

    init() {
        self.init(
            service: MockAccommodationService(),
            currentUserID: AccommodationMockIDs.currentUser
        )
    }

    init(
        service: any AccommodationService,
        currentUserID: UUID = AccommodationMockIDs.currentUser
    ) {
        _viewModel = State(
            initialValue: AccommodationViewModel(
                service: service,
                currentUserID: currentUserID
            )
        )
    }

    /// Synchronous preview entry — skips async loading entirely.
    init(previewViewModel: AccommodationViewModel) {
        _viewModel = State(initialValue: previewViewModel)
    }

    private var filteredPools: [AccommodationPool] {
        viewModel.pools.filter { pool in
            let matchesStatus = statusFilter == nil || pool.status == statusFilter
            let matchesSearch = searchText.isEmpty ||
                pool.name.localizedCaseInsensitiveContains(searchText) ||
                pool.location.localizedCaseInsensitiveContains(searchText) ||
                pool.roomTypes.localizedCaseInsensitiveContains(searchText)
            return matchesStatus && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.pools.isEmpty {
                    ProgressView("Loading stay…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    poolList
                }
            }
            .background(Color.conveneBackground)
            .navigationTitle("Stay")
            .searchable(text: $searchText, prompt: "Pools, locations or room types")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    filterMenu
                }
            }
            .refreshable {
                await viewModel.load()
            }
            .task {
                if viewModel.pools.isEmpty {
                    await viewModel.load()
                }
            }
            .sheet(isPresented: $showsRequestSheet) {
                AccommodationRequestSheet(
                    service: viewModel.service,
                    requesterID: viewModel.currentUserID
                ) {
                    Task { await viewModel.load() }
                }
            }
        }
    }

    private var poolList: some View {
        List {
            if let status = viewModel.myStatus {
                Section {
                    selfStatusCard(status)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                } header: {
                    Text("My stay")
                }
            }

            if let error = viewModel.errorMessage {
                Section {
                    Label(error, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.googleRed)
                }
            }

            Section {
                if filteredPools.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(filteredPools) { pool in
                        NavigationLink {
                            AccommodationPoolDetailView(
                                poolID: pool.id,
                                service: viewModel.service
                            )
                        } label: {
                            poolRow(pool)
                        }
                    }
                }
            } header: {
                HStack {
                    Text("Hostel pools")
                    Spacer()
                    Text("\(filteredPools.count)")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    private func selfStatusCard(_ status: SelfAccommodationStatus) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top) {
                Label(status.state.rawValue, systemImage: status.state.systemImage)
                    .font(.headline)
                    .foregroundStyle(status.state.tint)
                Spacer()
                Text(status.updatedAt, style: .relative)
                    .font(.caption)
                    .foregroundStyle(Color.conveneTextTertiary)
            }

            if let poolName = status.poolName, let roomNumber = status.roomNumber {
                HStack(spacing: Theme.Spacing.lg) {
                    AccommodationMetric(title: "Pool", value: poolName)
                    AccommodationMetric(title: "Room", value: roomNumber)
                }
            } else {
                Text("Request a room for yourself or submit one on another guest's behalf.")
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextSecondary)
            }

            if let checkIn = status.checkIn, let checkOut = status.checkOut {
                Text("\(checkIn.formatted(date: .abbreviated, time: .omitted)) – \(checkOut.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextSecondary)
            }

            Button {
                showsRequestSheet = true
            } label: {
                Label("Request stay", systemImage: "plus")
                    .font(.subheadline.weight(.medium))
            }
            .tint(Color.conveneAccent)
        }
        .padding(Theme.Spacing.lg)
        .conveneCardSurface()
    }

    private func poolRow(_ pool: AccommodationPool) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(pool.name)
                        .font(.headline)
                        .foregroundStyle(Color.conveneTextPrimary)
                    Label(pool.location, systemImage: "mappin.and.ellipse")
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                }
                Spacer()
                AccommodationStatusBadge(status: pool.status)
            }

            HStack(spacing: Theme.Spacing.xl) {
                AccommodationMetric(title: "Rooms", value: "\(pool.roomCount)")
                AccommodationMetric(title: "Allotted", value: "\(pool.allottedCount)/\(pool.capacity)")
            }

            Text(pool.roomTypes)
                .font(.caption)
                .foregroundStyle(Color.conveneTextSecondary)
                .lineLimit(1)

            Divider()

            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "clock.arrow.circlepath")
                Text(pool.latestStatus)
                    .lineLimit(1)
                Spacer()
                Text(pool.updatedAt, style: .relative)
            }
            .font(.caption)
            .foregroundStyle(Color.conveneTextTertiary)
        }
        .padding(.vertical, Theme.Spacing.sm)
    }

    private var filterMenu: some View {
        Menu {
            Button("All statuses") { statusFilter = nil }
            Divider()
            ForEach(AccommodationPoolStatus.allCases, id: \.self) { status in
                Button {
                    statusFilter = status
                } label: {
                    if statusFilter == status {
                        Label(status.rawValue, systemImage: "checkmark")
                    } else {
                        Text(status.rawValue)
                    }
                }
            }
        } label: {
            Image(systemName: statusFilter == nil ? "line.3.horizontal.decrease" : "line.3.horizontal.decrease.circle.fill")
        }
        .accessibilityLabel("Filter pools")
    }
}

struct AccommodationMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(.caption)
                .foregroundStyle(Color.conveneTextTertiary)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.conveneTextPrimary)
                .lineLimit(1)
        }
    }
}

struct AccommodationStatusBadge: View {
    let status: AccommodationPoolStatus

    var body: some View {
        Text(status.rawValue)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(status.tint)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xs)
            .background(status.tint.opacity(0.12), in: Capsule())
    }
}

extension AccommodationPoolStatus {
    var tint: Color {
        switch self {
        case .ready: .googleGreen
        case .fillingFast: .googleYellow
        case .full: .googleRed
        case .attention: .googleRed
        }
    }
}

extension SelfAccommodationState {
    var tint: Color {
        switch self {
        case .notRequested: .conveneTextSecondary
        case .requested: .googleYellow
        case .allotted: .googleGreen
        }
    }

    var systemImage: String {
        switch self {
        case .notRequested: "bed.double"
        case .requested: "clock.fill"
        case .allotted: "checkmark.circle.fill"
        }
    }
}

#Preview {
    let service = MockAccommodationService()
    let viewModel = AccommodationViewModel(
        service: service,
        currentUserID: AccommodationMockIDs.currentUser
    )
    viewModel.pools = MockAccommodationService.previewPools()
    viewModel.myStatus = MockAccommodationService.previewMyStatus()
    return AccommodationView(previewViewModel: viewModel)
}
