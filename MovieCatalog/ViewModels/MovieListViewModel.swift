//
//  MovieListViewModel.swift
//  MovieCatalog
//
//  Created by Dayô Araújo on 07/06/26.
//

import Foundation

@Observable
class MovieListViewModel {
    var movies: [Movie] = []
    var genres: [Genre] = []
    var selectedCategory: MovieCategory = .popular
    var isLoading = false
    var isLoadingMore = false
    var error: String?
    var searchQuery = ""
    var filters = SearchFilters()
    var showFilters = false

    private var currentPage = 1
    private var totalPages = 1
    private var searchTask: Task<Void, Never>?
    
    var canLoadMore: Bool { currentPage < totalPages }

    init() {
        Task {
            await fetchGenres()
            await fetchMovies(reset: true)
        }
    }

    func onSearchQueryChanged() {
        searchTask?.cancel()
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            guard !Task.isCancelled else { return }
            await fetchMovies(reset: true)
        }
    }

    func onCategoryChanged() {
        Task { await fetchMovies(reset: true) }
    }

    func onFiltersChanged() {
        Task { await fetchMovies(reset: true) }
    }

    func loadMore() {
        guard canLoadMore, !isLoadingMore else { return }
        Task { await fetchMovies(reset: false) }
    }

    func refresh() {
        Task { await fetchMovies(reset: true) }
    }

    // MovieListViewModel.swift — só o fetchMovies e fetchByCategory precisam mudar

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
                response = try await TMDbService.shared.searchMovies(query: searchQuery, page: currentPage)
            } else if filters.hasActiveFilters {
                response = try await TMDbService.shared.discoverMovies(filters: filters, page: currentPage)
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

    private func fetchByCategory(page: Int) async throws -> MovieResponse {
        switch selectedCategory {
        case .popular:
            return try await TMDbService.shared.fetchPopularMovies(page: page)
        case .nowPlaying:
            return try await TMDbService.shared.fetchNowPlayingMovies(page: page)
        case .topRated:
            return try await TMDbService.shared.fetchTopRatedMovies(page: page)
        case .upcoming:
            return try await TMDbService.shared.fetchUpcomingMovies(page: page)
        }
    }

    func fetchGenres() async {
        do {
            genres = try await TMDbService.shared.fetchGenres()
        } catch {
        }
    }

    func genreName(for id: Int) -> String {
        genres.first { $0.id == id }?.name ?? ""
    }
}

enum MovieCategory: String, CaseIterable, Identifiable {
    case popular = "popular"
    case nowPlaying = "now_playing"
    case topRated = "top_rated"
    case upcoming = "upcoming"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .popular: return "Populares"
        case .nowPlaying: return "Em Cartaz"
        case .topRated: return "Mais Bem Avaliados"
        case .upcoming: return "Em Breve"
        }
    }
}
