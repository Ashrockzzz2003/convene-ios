//
//  AccommodationPoolDetailView.swift
//  convene
//

import SwiftUI

@MainActor
struct AccommodationPoolDetailView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel: AccommodationPoolViewModel
    @State private var searchText = ""
    @State private var typeFilter: AccommodationRoomType?
    @State private var showsCreateRoom = false

    init(poolID: UUID, service: any AccommodationService) {
        _viewModel = State(
            initialValue: AccommodationPoolViewModel(poolID: poolID, service: service)
        )
    }

    private var filteredRooms: [AccommodationRoom] {
        guard let pool = viewModel.pool else { return [] }
        return pool.rooms.filter { room in
            let matchesType = typeFilter == nil || room.type == typeFilter
            let matchesSearch = searchText.isEmpty ||
                room.number.localizedCaseInsensitiveContains(searchText) ||
                room.floor.localizedCaseInsensitiveContains(searchText) ||
                room.type.rawValue.localizedCaseInsensitiveContains(searchText)
            return matchesType && matchesSearch
        }
        .sorted { $0.number.localizedStandardCompare($1.number) == .orderedAscending }
    }

    var body: some View {
        Group {
            if viewModel.isLoading && viewModel.pool == nil {
                ProgressView("Loading rooms…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let pool = viewModel.pool {
                roomList(pool)
            } else {
                ContentUnavailableView(
                    "Pool unavailable",
                    systemImage: "building.2.crop.circle",
                    description: Text(viewModel.errorMessage ?? "Try again shortly.")
                )
            }
        }
        .background(Color.conveneBackground)
        .navigationTitle(viewModel.pool?.name ?? "Pool")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $searchText, prompt: "Room number, floor or type")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                filterMenu
                Button {
                    showsCreateRoom = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add room")
            }
        }
        .refreshable {
            await viewModel.load()
        }
        .onAppear {
            Task { await viewModel.load() }
        }
        .sheet(isPresented: $showsCreateRoom) {
            AccommodationRoomFormSheet(mode: .create) { draft in
                await viewModel.saveRoom(draft, roomID: nil)
            }
        }
    }

    private func roomList(_ pool: AccommodationPool) -> some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    HStack {
                        AccommodationStatusBadge(status: pool.status)
                        Spacer()
                        Text(pool.updatedAt, style: .relative)
                            .font(.caption)
                            .foregroundStyle(Color.conveneTextTertiary)
                    }
                    Text(pool.location)
                        .font(.subheadline)
                        .foregroundStyle(Color.conveneTextSecondary)
                    HStack(spacing: Theme.Spacing.xl) {
                        AccommodationMetric(title: "Rooms", value: "\(pool.roomCount)")
                        AccommodationMetric(title: "Allotted", value: "\(pool.allottedCount)")
                        AccommodationMetric(title: "Capacity", value: "\(pool.capacity)")
                    }
                    Label(pool.latestStatus, systemImage: "clock.arrow.circlepath")
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                }
                .padding(.vertical, Theme.Spacing.sm)
            }

            if let error = viewModel.errorMessage {
                Section {
                    Label(error, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.googleRed)
                }
            }

            Section("Operations") {
                NavigationLink {
                    StatusTimelineEditorView(
                        target: .accommodationPool(pool.id),
                        title: "\(pool.name) Status",
                        service: appState.statusUpdateService
                    )
                } label: {
                    Label("Status updates", systemImage: "clock.arrow.circlepath")
                }
            }

            Section("Rooms · \(filteredRooms.count)") {
                if filteredRooms.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else {
                    ForEach(filteredRooms) { room in
                        NavigationLink {
                            AccommodationRoomDetailView(
                                room: room,
                                poolID: pool.id,
                                service: viewModel.service
                            )
                        } label: {
                            roomRow(room)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    private func roomRow(_ room: AccommodationRoom) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: room.availableBeds == 0 ? "bed.double.fill" : "bed.double")
                .font(.title3)
                .foregroundStyle(room.availableBeds == 0 ? Color.googleRed : Color.conveneAccent)
                .frame(width: 42, height: 42)
                .background(
                    (room.availableBeds == 0 ? Color.googleRed : Color.conveneAccent).opacity(0.1),
                    in: RoundedRectangle(cornerRadius: Theme.Radius.md)
                )

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack {
                    Text(room.number)
                        .font(.headline)
                    Text(room.type.rawValue)
                        .font(.caption)
                        .foregroundStyle(Color.conveneTextSecondary)
                }
                Text("\(room.floor) · \(room.occupancyLabel)")
                    .font(.subheadline)
                    .foregroundStyle(Color.conveneTextSecondary)
            }

            Spacer()

            Text(room.availableBeds == 0 ? "Full" : "\(room.availableBeds) free")
                .font(.caption.weight(.medium))
                .foregroundStyle(room.availableBeds == 0 ? Color.googleRed : Color.googleGreen)
        }
        .padding(.vertical, Theme.Spacing.xs)
    }

    private var filterMenu: some View {
        Menu {
            Button("All room types") { typeFilter = nil }
            Divider()
            ForEach(AccommodationRoomType.allCases) { type in
                Button {
                    typeFilter = type
                } label: {
                    if typeFilter == type {
                        Label(type.rawValue, systemImage: "checkmark")
                    } else {
                        Text(type.rawValue)
                    }
                }
            }
        } label: {
            Image(systemName: typeFilter == nil ? "line.3.horizontal.decrease" : "line.3.horizontal.decrease.circle.fill")
        }
        .accessibilityLabel("Filter rooms")
    }
}

#Preview {
    NavigationStack {
        AccommodationPoolDetailView(
            poolID: AccommodationMockIDs.northPool,
            service: MockAccommodationService()
        )
    }
    .environment(AppState())
}
