//
//  PostersView.swift
//  convene
//
//  PR tab root — posters, banners, and other publicity artwork.
//  Searchable, filterable catalog with drill-down detail and a create
//  sheet, styled after the Stay tab.
//
//  The service is injected through the initializer so the parent shell
//  (e.g. AppState wiring in MainTabView) can supply a real implementation;
//  the mock is the default.
//

import SwiftUI

struct PostersView: View {
    private let service: PosterService

    @State private var viewModel: PostersListViewModel
    @State private var path: [Poster] = []
    @State private var showCreateSheet = false

    init(service: PosterService = MockPosterService()) {
        self.service = service
        _viewModel = State(initialValue: PostersListViewModel())
    }

    /// Synchronous preview entry — skips async loading entirely.
    init(service: PosterService = MockPosterService(), previewViewModel: PostersListViewModel) {
        self.service = service
        _viewModel = State(initialValue: previewViewModel)
    }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if viewModel.isLoading && !viewModel.hasLoadedOnce {
                    ProgressView("Loading PR…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .accessibilityLabel("Loading PR requests")
                } else if let errorMessage = viewModel.errorMessage, viewModel.posters.isEmpty {
                    errorState(errorMessage)
                } else if viewModel.posters.isEmpty && viewModel.hasLoadedOnce {
                    emptyState
                } else {
                    posterList
                }
            }
            .background(Color.conveneBackground)
            .navigationTitle("PR")
            .searchable(
                text: $viewModel.searchText,
                prompt: "Posters, banners, venues or events"
            )
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    filterMenu
                    Button {
                        showCreateSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("New PR request")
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

    // MARK: - List

    private var posterList: some View {
        List {
            if let error = viewModel.errorMessage {
                Section {
                    Label(error, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.googleRed)
                }
            }

            Section {
                if viewModel.filteredPosters.isEmpty {
                    noResultsRow
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(viewModel.filteredPosters) { poster in
                        NavigationLink(value: poster) {
                            PosterRowView(poster: poster)
                        }
                    }
                }
            } header: {
                HStack {
                    Text("Requests")
                    Spacer()
                    Text("\(viewModel.filteredPosters.count)")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .animation(.default, value: viewModel.filteredPosters)
    }

    // MARK: - States

    private var noResultsRow: some View {
        ContentUnavailableView {
            Label("No Matches", systemImage: "line.3.horizontal.decrease.circle")
        } description: {
            Text("No requests match the current search or filters.")
        } actions: {
            if viewModel.hasActiveFilters {
                Button("Clear Filters") {
                    viewModel.clearFilters()
                }
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No PR Requests", systemImage: "photo.on.rectangle.angled")
        } description: {
            Text("Request a poster or banner for a venue or event and it will show up here.")
        } actions: {
            Button("New Request") {
                showCreateSheet = true
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private func errorState(_ message: String) -> some View {
        ContentUnavailableView {
            Label("Couldn't Load PR", systemImage: "wifi.exclamationmark")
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
                    : "line.3.horizontal.decrease"
            )
        }
        .accessibilityLabel(
            viewModel.hasActiveFilters ? "Filter requests, filters active" : "Filter requests"
        )
    }
}

// MARK: - Previews

#Preview("PR") {
    let viewModel = PostersListViewModel()
    viewModel.posters = MockPosterSeed.posters
    viewModel.venues = MockPosterSeed.venueRefs
    viewModel.hasLoadedOnce = true
    return PostersView(previewViewModel: viewModel)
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
