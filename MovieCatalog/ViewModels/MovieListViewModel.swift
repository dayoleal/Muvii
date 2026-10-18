//
//  MovieListViewModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

/// A view model responsible for managing the state, pagination, and fetching logic for a list of movies
///
/// `MovieListViewModel` handles multiple data streams, including category-based browsing,
/// text-based searching, and filtering
@Observable
class MovieListViewModel {
    var movies: [Movie] = []
    var genres: [Genre] = []
    var selectedCategory: MovieCategory = .indie
    var isLoading = false
    var isLoadingMore = false
    var error: String?
    var searchQuery = ""
    var filters = SearchFilters()
    var showFilters = false

    private let service: TMDbService
    private var currentPage = 1
    private var totalPages = 1
    private var searchTask: Task<Void, Never>?
    
    var canLoadMore: Bool { currentPage < totalPages }

    /// Creates the view model.
    ///
    /// - Parameters:
    ///   - service: Where movies come from. Tests pass a service backed by a stubbed session.
    ///   - loadsOnInit: When `true` the genres and the first page are fetched right away.
    init(service: TMDbService = .shared, loadsOnInit: Bool = true) {
        self.service = service
        guard loadsOnInit else { return }
        Task {
            await fetchGenres()
            await fetchMovies(reset: true)
        }
    }

    /// This method introduces a 0.5-second delay to prevent spamming the API
    /// while the user is typing in the search bar.
    func onSearchQueryChanged() {
        searchTask?.cancel()
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            await fetchMovies(reset: true)
        }
    }

    /// Triggers a fresh fetch operation when the user selects a new movie category.
    func onCategoryChanged() {
        Task { await fetchMovies(reset: true) }
    }

    /// Triggers a fresh fetch operation when the search filters are updated.
    func onFiltersChanged() {
        Task { await fetchMovies(reset: true) }
    }

    /// Initiates a fetch for the next page of movies if pagination is available
    func loadMore() {
        guard canLoadMore, !isLoadingMore else { return }
        Task { await fetchMovies(reset: false) }
    }

    /// Resets the current list and fetches the first page of movies.
    func refresh() {
        Task { await fetchMovies(reset: true) }
    }

    /// Asynchronously fetches movies based on the current search query and filters
    ///
    /// - Parameter reset: If `true`, the current movie list is cleared and the pagination
    /// resets to page 1. If `false`, the fetched movies are appended to the existing list
    func fetchMovies(reset: Bool) async {
        if reset {
            isLoading = true
            currentPage = 1
        } else {
            isLoadingMore = true
            currentPage += 1
        }
        error = nil

        do {
            let response: MovieResponse

            if !searchQuery.trimmingCharacters(in: .whitespaces).isEmpty {
                response = try await service.searchMovies(query: searchQuery, page: currentPage)
            } else if filters.hasActiveFilters {
                response = try await service.discoverMovies(filters: filters, page: currentPage)
            } else {
                response = try await fetchByCategory(page: currentPage)
            }

            totalPages = response.totalPages

            if reset {
                movies = response.results
            } else {
                let existing = Set(movies.map(\.id))
                let newMovies = response.results.filter { !existing.contains($0.id) }
                movies.append(contentsOf: newMovies)
            }
        } catch {
            if reset { movies = [] }
            currentPage = reset ? 1 : currentPage - 1
            self.error = error.localizedDescription
        }

        isLoading = false
        isLoadingMore = false
    }

    /// A method that routes the fetch request to the appropriate TMDB service method
    /// based on the selected category
    ///
    /// - Parameter page: The specific page number to retrieve.
    /// - Returns: A `MovieResponse` containing the paginated results
    /// - Throws: An error if the network request fails
    private func fetchByCategory(page: Int) async throws -> MovieResponse {
        switch selectedCategory {
        case .popular:
            return try await service.fetchPopularMovies(page: page)
        case .nowPlaying:
            return try await service.fetchNowPlayingMovies(page: page)
        case .indie:
            return try await service.fetchIndieMovies(page: page)
        case .classics:
            return try await service.fetchClassicMovies(page: page)
        }
    }

    /// Asynchronously fetches the list of available movie genres from the TMDB API
    ///
    /// The retrieved genres are stored locally to resolve genre IDs into readable names
    func fetchGenres() async {
        do {
            genres = try await service.fetchGenres()
        } catch {
        }
    }

    /// Resolves a genre ID to its corresponding name
    ///
    /// - Parameter id: The unique identifier of the genre
    /// - Returns: The name of the genre, or an empty string if not found
    func genreName(for id: Int) -> String {
        genres.first { $0.id == id }?.name ?? ""
    }
}

/// The browsing categories ("sessions") of the home screen.
///
/// The app opens on the independent and classic selections; the mainstream lists are kept as the last two.
/// The order of the cases is the order of the pills on the home screen.
enum MovieCategory: String, CaseIterable, Identifiable {
    /// Films from independent and arthouse studios and distributors (A24, NEON, MUBI, Criterion, Janus...).
    case indie = "indie"
    /// Acclaimed films released up to 1979.
    case classics = "classics"
    case nowPlaying = "now_playing"
    case popular = "popular"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .indie: return "Indie"
        case .classics: return "Clássicos"
        case .nowPlaying: return "Em Cartaz"
        case .popular: return "Populares"
        }
    }
}
