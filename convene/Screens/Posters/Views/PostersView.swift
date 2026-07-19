//
//  PostersView.swift
//  convene
//
//  Posters tab root — searchable, filterable catalog of event/venue
//  posters with drill-down detail and a create sheet.
//
//  The service is injected through the initializer so the parent shell
//  (e.g. AppState wiring in MainTabView) can supply a real implementation;
//  the mock is the default.
//

import SwiftUI

struct PostersView: View {
    private let service: PosterService

    @State private var viewModel = PostersListViewModel()
    @State private var path: [Poster] = []
    @State private var showCreateSheet = false

    init(service: PosterService = MockPosterService()) {
        self.service = service
    }

    var body: some View {
        NavigationStack(path: $path) {
            content
                .background(Color.conveneBackground)
                .navigationTitle("Posters")
                .navigationBarTitleDisplayMode(.large)
                .searchable(
                    text: $viewModel.searchText,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search posters, venues, events"
                )
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        filterMenu
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showCreateSheet = true
                        } label: {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel("New poster")
                    }
                }
                .navigationDestination(for: Poster.self) { poster in
                    PosterDetailView(poster: poster, service: service)
                }
                .sheet(isPresented: $showCreateSheet) {
                    PosterFormSheet(service: service) {
                        Task { await viewModel.refreshQuietly(using: service) }
                    }
                }
                .refreshable {
                    await viewModel.load(using: service)
                }
                .task {
                    if !viewModel.hasLoadedOnce {
                        await viewModel.load(using: service)
                    }
                }
                .onChange(of: path) { _, newPath in
                    if newPath.isEmpty {
                        Task { await viewModel.refreshQuietly(using: service) }
                    }
                }
        }
        .tint(Color.conveneAccent)
    }

    // MARK: - Content states

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading && !viewModel.hasLoadedOnce {
            loadingState
        } else if let errorMessage = viewModel.errorMessage, viewModel.posters.isEmpty {
            errorState(errorMessage)
        } else if viewModel.posters.isEmpty && viewModel.hasLoadedOnce {
            emptyState
        } else if viewModel.filteredPosters.isEmpty {
            noResultsState
        } else {
            posterList
        }
    }

    private var posterList: some View {
        List {
            if viewModel.hasActiveFilters {
                activeFiltersRow
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }

            Section {
                ForEach(viewModel.filteredPosters) { poster in
                    NavigationLink(value: poster) {
                        PosterRowView(poster: poster)
                    }
                }
            } footer: {
                Text(countSummary)
                    .accessibilityLabel(countSummary)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .animation(.default, value: viewModel.filteredPosters)
    }

    private var countSummary: String {
        let count = viewModel.filteredPosters.count
        return count == 1 ? "1 poster" : "\(count) posters"
    }

    private var loadingState: some View {
        VStack(spacing: Theme.Spacing.md) {
            ProgressView()
            Text("Loading posters…")
                .font(.subheadline)
                .foregroundStyle(Color.conveneTextSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityLabel("Loading posters")
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Posters Yet", systemImage: "photo.on.rectangle.angled")
        } description: {
            Text("Request artwork for a venue or event and it will show up here.")
        } actions: {
            Button("New Poster") {
                showCreateSheet = true
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var noResultsState: some View {
        ContentUnavailableView {
            Label("No Matches", systemImage: "line.3.horizontal.decrease.circle")
        } description: {
            Text("No posters match the current search or filters.")
        } actions: {
            if viewModel.hasActiveFilters {
                Button("Clear Filters") {
                    viewModel.clearFilters()
                }
            }
        }
    }

    private func errorState(_ message: String) -> some View {
        ContentUnavailableView {
            Label("Couldn't Load Posters", systemImage: "wifi.exclamationmark")
        } description: {
            Text(message)
        } actions: {
            Button("Try Again") {
                Task { await viewModel.load(using: service) }
            }
            .buttonStyle(.borderedProminent)
        }
    }

    // MARK: - Filters

    private var filterMenu: some View {
        Menu {
            Picker("Status", selection: $viewModel.statusFilter) {
                Text("Any Status").tag(PosterStatus?.none)
                ForEach(PosterStatus.allCases) { status in
                    Label(status.displayName, systemImage: status.systemImage)
                        .tag(PosterStatus?.some(status))
                }
            }

            Picker("Type", selection: $viewModel.typeFilter) {
                Text("Any Type").tag(PosterType?.none)
                ForEach(PosterType.allCases) { type in
                    Label(type.displayName, systemImage: type.systemImage)
                        .tag(PosterType?.some(type))
                }
            }

            Picker("Venue", selection: $viewModel.venueFilter) {
                Text("Any Venue").tag(PosterVenueRef?.none)
                ForEach(viewModel.venues) { venue in
                    Text(venue.name).tag(PosterVenueRef?.some(venue))
                }
            }

            if viewModel.hasActiveFilters {
                Divider()
                Button("Clear Filters", role: .destructive) {
                    viewModel.clearFilters()
                }
            }
        } label: {
            Image(
                systemName: viewModel.hasActiveFilters
                    ? "line.3.horizontal.decrease.circle.fill"
                    : "line.3.horizontal.decrease.circle"
            )
        }
        .accessibilityLabel(
            viewModel.hasActiveFilters ? "Filter posters, filters active" : "Filter posters"
        )
    }

    private var activeFiltersRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                if let status = viewModel.statusFilter {
                    filterChip(status.displayName) { viewModel.statusFilter = nil }
                }
                if let type = viewModel.typeFilter {
                    filterChip(type.displayName) { viewModel.typeFilter = nil }
                }
                if let venue = viewModel.venueFilter {
                    filterChip(venue.name) { viewModel.venueFilter = nil }
                }
            }
        }
    }

    private func filterChip(_ title: String, onRemove: @escaping () -> Void) -> some View {
        Button(action: onRemove) {
            HStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(.caption.weight(.medium))
                Image(systemName: "xmark")
                    .font(.caption2.weight(.semibold))
            }
            .foregroundStyle(Color.conveneAccent)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .background(Color.conveneAccent.opacity(0.12), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Remove \(title) filter")
    }
}

// MARK: - Previews

#Preview("Posters") {
    PostersView()
}

#Preview("Loading") {
    PostersView(service: PosterPreviewService(behavior: .neverLoads))
}

#Preview("Empty") {
    PostersView(service: PosterPreviewService(behavior: .empty))
}

#Preview("Error") {
    PostersView(service: PosterPreviewService(behavior: .failing))
}

/// Preview-only service used to exercise loading/empty/error states.
struct PosterPreviewService: PosterService {
    enum Behavior {
        case empty
        case failing
        case neverLoads
    }

    let behavior: Behavior

    func fetchPosters() async throws -> [Poster] {
        switch behavior {
        case .empty:
            return []
        case .failing:
            throw PosterServiceError.posterNotFound
        case .neverLoads:
            try await Task.sleep(for: .seconds(3_600))
            return []
        }
    }

    func fetchPoster(id: UUID) async throws -> Poster {
        throw PosterServiceError.posterNotFound
    }

    func fetchVenueRefs() async throws -> [PosterVenueRef] {
        behavior == .failing ? [] : MockPosterSeed.venueRefs
    }

    func fetchEventRefs(venueId: UUID) async throws -> [PosterEventRef] {
        []
    }

    func createPoster(_ draft: PosterDraft, requestedBy: String) async throws -> Poster {
        throw PosterServiceError.posterNotFound
    }

    func updatePoster(id: UUID, draft: PosterDraft, editorName: String) async throws -> Poster {
        throw PosterServiceError.posterNotFound
    }

    func submitForReview(id: UUID, actorName: String) async throws -> Poster {
        throw PosterServiceError.posterNotFound
    }

    func approvePoster(id: UUID, reviewerName: String) async throws -> Poster {
        throw PosterServiceError.posterNotFound
    }

    func rejectPoster(id: UUID, reason: String, reviewerName: String) async throws -> Poster {
        throw PosterServiceError.posterNotFound
    }

    func cancelPoster(id: UUID, actorName: String) async throws -> Poster {
        throw PosterServiceError.posterNotFound
    }

    func fetchComments(posterId: UUID) async throws -> [PosterComment] {
        []
    }

    func addComment(posterId: UUID, message: String, authorName: String) async throws -> PosterComment {
        throw PosterServiceError.posterNotFound
    }

    func fetchTimeline(posterId: UUID) async throws -> [PosterTimelineEntry] {
        []
    }
}
